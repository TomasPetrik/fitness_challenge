package main

import (
	"context"
	"database/sql"
	"fmt"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"

	"fitness_challenge/backend/internal/accesspreview"
	"fitness_challenge/backend/internal/admin"
	"fitness_challenge/backend/internal/apidebuglog"
	"fitness_challenge/backend/internal/appupdate"
	"fitness_challenge/backend/internal/auth"
	"fitness_challenge/backend/internal/catalog"
	"fitness_challenge/backend/internal/config"
	"fitness_challenge/backend/internal/db"
	"fitness_challenge/backend/internal/deliveryproof"
	"fitness_challenge/backend/internal/device"
	"fitness_challenge/backend/internal/devicestate"
	"fitness_challenge/backend/internal/entitlement"
	"fitness_challenge/backend/internal/gopay"
	"fitness_challenge/backend/internal/httpapi"
	"fitness_challenge/backend/internal/iap"
	"fitness_challenge/backend/internal/mail"
	"fitness_challenge/backend/internal/payment"
	"fitness_challenge/backend/internal/paymentsettings"
	"fitness_challenge/backend/internal/training"
	"fitness_challenge/backend/internal/trainingplan"
)

func main() {
	log := slog.New(slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{Level: slog.LevelInfo}))
	if len(os.Args) < 2 {
		fatal(log, "usage: fch-api <serve|migrate|admin>")
	}
	switch os.Args[1] {
	case "serve":
		if err := runServe(log); err != nil {
			fatal(log, err.Error())
		}
	case "migrate":
		if len(os.Args) < 3 || os.Args[2] != "up" {
			fatal(log, "usage: fch-api migrate up")
		}
		if err := runMigrate(log); err != nil {
			fatal(log, err.Error())
		}
	case "admin":
		if len(os.Args) < 4 || os.Args[2] != "create" {
			fatal(log, "usage: fch-api admin create <username>")
		}
		if err := runAdminCreate(log, os.Args[3]); err != nil {
			fatal(log, err.Error())
		}
	default:
		fatal(log, "unknown command")
	}
}

func fatal(log *slog.Logger, msg string) {
	log.Error(msg)
	os.Exit(1)
}

func openDB(log *slog.Logger) (*sql.DB, config.Config) {
	cfg, err := config.Load()
	if err != nil {
		fatal(log, err.Error())
	}
	sqlDB, err := db.Open(cfg.DatabaseDSN)
	if err != nil {
		fatal(log, err.Error())
	}
	return sqlDB, cfg
}

func runMigrate(log *slog.Logger) error {
	sqlDB, _ := openDB(log)
	defer sqlDB.Close()
	if err := db.MigrateUp(sqlDB); err != nil {
		return err
	}
	log.Info("migrations applied")
	return nil
}

func runAdminCreate(log *slog.Logger, username string) error {
	password := os.Getenv("FCH_ADMIN_PASSWORD")
	if password == "" {
		fmt.Fprint(os.Stderr, "Admin password: ")
		pw, err := readPassword()
		if err != nil {
			return err
		}
		password = pw
	}
	if len(password) < 10 {
		return fmt.Errorf("password too short")
	}
	sqlDB, _ := openDB(log)
	defer sqlDB.Close()
	if err := (&admin.Store{DB: sqlDB}).CreateAdmin(username, password); err != nil {
		return err
	}
	log.Info("admin created", "username", username)
	return nil
}

func readPassword() (string, error) {
	buf := make([]byte, 0, 64)
	tmp := make([]byte, 1)
	for {
		n, err := os.Stdin.Read(tmp)
		if n > 0 {
			if tmp[0] == '\n' || tmp[0] == '\r' {
				break
			}
			buf = append(buf, tmp[0])
		}
		if err != nil {
			break
		}
	}
	return strings.TrimSpace(string(buf)), nil
}

func runServe(log *slog.Logger) error {
	sqlDB, cfg := openDB(log)
	defer sqlDB.Close()
	tmpl, err := admin.LoadTemplates()
	if err != nil {
		return err
	}
	deviceSvc := &device.Service{DB: sqlDB, HMACKey: cfg.DeviceIDHMACKey}
	updateSvc := appupdate.New(sqlDB)
	accessSvc := accesspreview.New(sqlDB)
	if err := accessSvc.Reload(context.Background()); err != nil {
		log.Warn("access preview unavailable", "err", err)
	}
	proofSvc := &deliveryproof.Service{DB: sqlDB}
	catalogSvc := &catalog.Service{DB: sqlDB, Dir: cfg.ProgramsDir, WebRoot: cfg.WebRoot}
	if err := catalogSvc.RepublishAllWebPlans(context.Background()); err != nil {
		log.Warn("could not publish plan pages to web root", "err", err)
	}
	goPayRegistry := gopay.NewRegistry(gopay.Credentials{
		GoID: cfg.GoPayProdGoID, ClientID: cfg.GoPayProdClientID, ClientSecret: cfg.GoPayProdClientSecret,
	}, gopay.Credentials{
		GoID: cfg.GoPaySandboxGoID, ClientID: cfg.GoPaySandboxClientID, ClientSecret: cfg.GoPaySandboxClientSecret,
	})
	paySettingsSvc := &paymentsettings.Service{DB: sqlDB}
	if err := paySettingsSvc.Reload(context.Background()); err != nil {
		log.Warn("payment settings unavailable", "err", err)
	}
	adminH := &admin.Handler{
		Store: &admin.Store{DB: sqlDB}, DB: sqlDB, Updates: updateSvc, Access: accessSvc,
		Catalog:      catalogSvc,
		Entitlements: &entitlement.Service{DB: sqlDB}, Proof: proofSvc, Tmpl: tmpl,
		GoPay: goPayRegistry, PaySettings: paySettingsSvc,
	}
	deviceH := &device.Handler{Service: deviceSvc}
	trainingH := &training.Handler{Service: &training.Service{DB: sqlDB}}
	stateH := &devicestate.Handler{Service: &devicestate.Service{DB: sqlDB}}
	planH := &trainingplan.Handler{Service: &trainingplan.Service{DB: sqlDB}}
	apiDebugLogStore := &apidebuglog.Store{DB: sqlDB}
	apiDebugLogH := &apidebuglog.Handler{Store: apiDebugLogStore}
	mail.LetterFromEmail = cfg.EmailFrom
	provider := "log"
	var next mail.Sender = mail.LogSender{Log: log, FromName: cfg.EmailFromName, FromEmail: cfg.EmailFrom}
	if cfg.EmailProvider == "resend" && cfg.EmailAPIKey != "" {
		next = mail.ResendSender{APIKey: cfg.EmailAPIKey, FromName: cfg.EmailFromName, FromEmail: cfg.EmailFrom}
		provider = "resend"
	} else if cfg.EmailProvider == "resend" {
		log.Warn("email provider resend has no API key; codes will not be delivered")
	}
	sender := mail.RecordingSender{Next: next, Record: mail.Store{DB: sqlDB}, Provider: provider}
	adminH.Mail = sender
	if len(cfg.JWTSecret) == 0 {
		log.Warn("JWT_ACCESS_SECRET is empty; account routes stay unavailable")
	}
	authH := &auth.Handler{Service: &auth.Service{
		DB:      sqlDB,
		Mail:    sender,
		OnLogin: proofSvc,
		Cfg: auth.Config{
			JWTSecret:      cfg.JWTSecret,
			AccessTTL:      cfg.AccessTTL,
			RefreshTTL:     cfg.RefreshTTL,
			OTPTTL:         cfg.OTPTTL,
			OTPMaxAttempts: cfg.OTPMaxAttempts,
			OTPCooldown:    cfg.OTPCooldown,
			PublicBaseURL:  cfg.PublicBaseURL,
			ReplyTo:        cfg.EmailReplyTo,
			ReviewEmail:    cfg.AppleReviewEmail,
			ReviewCode:     cfg.AppleReviewCode,
		},
	}}
	trainingH.UserID = authH.UserID
	stateH.UserID = authH.UserID
	planH.UserID = authH.UserID
	accessSvc.LiveUserID = authH.LiveUserID

	var playVerifier iap.PlayVerifier
	if play, err := iap.NewGooglePlay(context.Background(), cfg.GooglePlayPackage, cfg.GooglePlayCreds); err != nil {
		if cfg.GooglePlayCreds != "" {
			log.Warn("google play verify client unavailable", "err", err)
		}
	} else {
		playVerifier = play
		adminH.GooglePlay = play
	}
	iapSvc := &iap.Service{
		DB:           sqlDB,
		Entitlements: adminH.Entitlements,
		Play:         playVerifier,
		Email:        authH.Service.PrimaryEmail,
	}
	if appleVerifier, err := iap.ProductionAppleVerifier(); err != nil {
		log.Warn("apple jws verifier unavailable", "err", err)
	} else if appleAPI, err := iap.NewAppStoreClient(
		cfg.AppleIssuerID, cfg.AppleKeyID, cfg.AppleBundleID, cfg.ApplePrivateKeyFile, cfg.ApplePrivateKey,
	); err != nil {
		if cfg.AppleIssuerID != "" || cfg.AppleKeyID != "" || cfg.ApplePrivateKeyFile != "" || cfg.ApplePrivateKey != "" {
			log.Warn("apple app store api client unavailable", "err", err)
		}
	} else {
		adminH.AppleStore = appleAPI
		iapSvc.Apple = &iap.AppleRuntime{
			BundleID:      cfg.AppleBundleID,
			Environment:   cfg.AppleStoreEnvironment,
			AcceptSandbox: cfg.AppleAcceptSandbox,
			Verifier:      appleVerifier,
			API:           appleAPI,
			Ledger: &iap.SQLLedger{
				DB:    sqlDB,
				Email: authH.Service.PrimaryEmail,
			},
			Entitlements: iap.EntitlementAdapter(adminH.Entitlements),
		}
	}
	iapH := &iap.Handler{Service: iapSvc}

	mux := http.NewServeMux()
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, r *http.Request) {
		httpapi.WriteJSON(w, http.StatusOK, map[string]string{
			"status": "ok",
			"env":    cfg.Environment,
		})
	})
	mux.HandleFunc("GET /api/v1/app/config", (&appupdate.Handler{
		Service: updateSvc, Access: accessSvc, Catalog: catalogSvc,
	}).Config)
	catalogH := &catalog.Handler{Service: adminH.Catalog}
	mux.HandleFunc("GET /api/v1/products", catalogH.List)
	mux.HandleFunc("GET /plans/{slug}", catalogH.PlanPage)
	payH := &payment.Handler{Service: &payment.Service{
		DB:                       sqlDB,
		GoPay:                    goPayRegistry,
		PaySettings:              paySettingsSvc,
		Entitlements:             adminH.Entitlements,
		Proof:                    proofSvc,
		Mail:                     sender,
		ProgramsDir:              cfg.ProgramsDir,
		LinkSecret:               cfg.DeviceIDHMACKey,
		PublicBaseURL:            cfg.PublicBaseURL,
		LegacyReturnHosts:        cfg.LegacyReturnHosts,
		SandboxGrantEntitlements: cfg.GoPaySandboxGrantEntitlements,
	}}
	mux.HandleFunc("POST /api/v1/payments/gopay/create", payH.Create)
	mux.HandleFunc("GET /api/v1/payments/gopay/webhook", payH.Webhook)
	mux.HandleFunc("POST /api/v1/payments/gopay/webhook", payH.Webhook)
	mux.HandleFunc("GET /api/v1/payments/gopay/return-status", payH.ReturnStatus)
	mux.HandleFunc("GET /api/v1/checkout/config", payH.CheckoutConfig)
	mux.HandleFunc("POST /api/v1/webhooks/resend", proofSvc.ResendWebhook)
	mux.HandleFunc("GET /api/v1/orders/{id}/download", payH.Download)
	mux.HandleFunc("GET /api/v1/me/programs/{productID}/pdf", func(w http.ResponseWriter, r *http.Request) {
		userID, ok := authH.UserID(w, r)
		if !ok {
			return
		}
		payH.ProgramPDF(w, r, userID)
	})
	mux.HandleFunc("GET /api/v1/me/programs/{productID}/plan", func(w http.ResponseWriter, r *http.Request) {
		userID, ok := authH.UserID(w, r)
		if !ok {
			return
		}
		payH.ProgramPlan(w, r, userID)
	})

	registerLimit := httpapi.NewIPRateLimiter(30, time.Minute)
	mux.Handle("POST /api/v1/devices/register", registerLimit.Middleware(http.HandlerFunc(deviceH.Register)))

	codeLimit := httpapi.NewIPRateLimiter(10, time.Minute)
	mux.Handle("POST /api/v1/auth/register", codeLimit.Middleware(http.HandlerFunc(authH.Register)))
	mux.Handle("POST /api/v1/auth/login", codeLimit.Middleware(http.HandlerFunc(authH.Login)))
	mux.Handle("POST /api/v1/auth/request-code", codeLimit.Middleware(http.HandlerFunc(authH.RequestCode)))
	mux.Handle("POST /api/v1/auth/verify-code", codeLimit.Middleware(http.HandlerFunc(authH.VerifyCode)))
	mux.Handle("POST /api/v1/auth/refresh", http.HandlerFunc(authH.Refresh))
	mux.Handle("POST /api/v1/auth/logout", http.HandlerFunc(authH.Logout))
	mux.Handle("POST /api/v1/auth/logout-all", http.HandlerFunc(authH.LogoutAll))
	mux.Handle("GET /api/v1/auth/me", http.HandlerFunc(authH.Me))
	mux.Handle("DELETE /api/v1/auth/account", http.HandlerFunc(authH.DeleteAccount))
	entH := &entitlement.Handler{Service: adminH.Entitlements}
	mux.HandleFunc("GET /api/v1/me/entitlements", func(w http.ResponseWriter, r *http.Request) {
		userID, ok := authH.UserID(w, r)
		if !ok {
			return
		}
		entH.Mine(w, r, userID)
	})
	mux.HandleFunc("POST /api/v1/purchases/google/verify", func(w http.ResponseWriter, r *http.Request) {
		userID, ok := authH.UserID(w, r)
		if !ok {
			return
		}
		iapH.VerifyGoogle(w, r, userID)
	})
	mux.HandleFunc("POST /api/v1/purchases/apple/verify", func(w http.ResponseWriter, r *http.Request) {
		userID, ok := authH.UserID(w, r)
		if !ok {
			return
		}
		iapH.VerifyApple(w, r, userID)
	})
	mux.HandleFunc("POST /api/v1/purchases/apple/sync", func(w http.ResponseWriter, r *http.Request) {
		userID, ok := authH.UserID(w, r)
		if !ok {
			return
		}
		iapH.SyncApple(w, r, userID)
	})
	mux.HandleFunc("POST /api/v1/webhooks/apple", iapH.AppleNotification)
	mux.Handle("GET /api/v1/auth/sessions", http.HandlerFunc(authH.Sessions))
	mux.Handle("DELETE /api/v1/auth/sessions/{id}", http.HandlerFunc(authH.DeleteSession))

	auth := device.AuthMiddleware(deviceSvc)
	mux.Handle("POST /api/v1/devices/release-account", auth(http.HandlerFunc(authH.ReleaseGuestDevice)))
	mux.Handle("GET /api/v1/trainings", http.HandlerFunc(trainingH.List))
	mux.Handle("GET /api/v1/trainings/{clientID}", http.HandlerFunc(trainingH.Get))
	mux.Handle("POST /api/v1/trainings", http.HandlerFunc(trainingH.Save))
	mux.Handle("POST /api/v1/trainings/supersede", http.HandlerFunc(trainingH.Supersede))
	mux.Handle("POST /api/v1/trainings/restore", http.HandlerFunc(trainingH.Restore))
	mux.Handle("GET /api/v1/trainings/archive", http.HandlerFunc(trainingH.Archive))
	mux.Handle("GET /api/v1/profile", http.HandlerFunc(stateH.GetProfile))
	mux.Handle("PUT /api/v1/profile", http.HandlerFunc(stateH.PutProfile))
	mux.Handle("GET /api/v1/settings", http.HandlerFunc(stateH.GetSettings))
	mux.Handle("PUT /api/v1/settings", http.HandlerFunc(stateH.PutSettings))
	mux.Handle("GET /api/v1/training-plans", http.HandlerFunc(planH.Get))
	mux.Handle("PUT /api/v1/training-plans", http.HandlerFunc(planH.Put))
	mux.Handle("POST /api/v1/debug/api-call-logs", auth(http.HandlerFunc(apiDebugLogH.Upload)))
	mux.Handle("DELETE /api/v1/debug/api-call-logs", auth(http.HandlerFunc(apiDebugLogH.DeleteMine)))

	loginLimit := httpapi.NewIPRateLimiter(10, time.Minute)
	mux.Handle("GET /admin/login", http.HandlerFunc(adminH.LoginForm))
	mux.Handle("POST /admin/login", loginLimit.Middleware(http.HandlerFunc(adminH.LoginSubmit)))
	mux.Handle("POST /admin/logout", adminH.RequireAuth(http.HandlerFunc(adminH.Logout)))
	mux.Handle("GET /admin", adminH.RequireAuth(http.HandlerFunc(adminH.Dashboard)))
	mux.Handle("GET /admin/accounts", adminH.RequireAuth(http.HandlerFunc(adminH.Accounts)))
	mux.Handle("GET /admin/accounts/{id}", adminH.RequireAuth(http.HandlerFunc(adminH.AccountDetail)))
	mux.Handle("GET /admin/accounts/{id}/devices/{deviceID}", adminH.RequireAuth(http.HandlerFunc(adminH.AccountDevice)))
	mux.Handle("GET /admin/accounts/{id}/devices/{deviceID}/trainings/{trainingID}", adminH.RequireAuth(http.HandlerFunc(adminH.AccountDeviceTraining)))
	mux.Handle("GET /admin/accounts/{id}/trainings/{trainingID}", adminH.RequireAuth(http.HandlerFunc(adminH.AccountTraining)))
	mux.Handle("GET /admin/devices", adminH.RequireAuth(http.HandlerFunc(adminH.Devices)))
	mux.Handle("GET /admin/devices/{id}", adminH.RequireAuth(http.HandlerFunc(adminH.DeviceDetail)))
	mux.Handle("POST /admin/devices/{id}/access", adminH.RequireAuth(http.HandlerFunc(adminH.DeviceAccessPost)))
	mux.Handle("POST /admin/devices/{id}/delete", adminH.RequireAuth(http.HandlerFunc(adminH.DeviceDelete)))
	mux.Handle("POST /admin/accounts/{id}/access", adminH.RequireAuth(http.HandlerFunc(adminH.AccountAccessPost)))
	mux.Handle("POST /admin/accounts/{id}/delete", adminH.RequireAuth(http.HandlerFunc(adminH.AccountDelete)))
	mux.Handle("GET /admin/devices/{id}/trainings/{trainingID}", adminH.RequireAuth(http.HandlerFunc(adminH.DeviceTraining)))
	mux.Handle("GET /admin/trainings/{id}", adminH.RequireAuth(http.HandlerFunc(adminH.TrainingDetail)))
	mux.Handle("GET /admin/entitlements", adminH.RequireAuth(http.HandlerFunc(adminH.EntitlementsGet)))
	mux.Handle("GET /admin/operations", adminH.RequireAuth(http.HandlerFunc(adminH.Operations)))
	mux.Handle("GET /admin/orders", adminH.RequireAuth(http.HandlerFunc(adminH.Orders)))
	mux.Handle("GET /admin/payments", adminH.RequireAuth(http.HandlerFunc(adminH.Payments)))
	mux.Handle("POST /admin/payments", adminH.RequireAuth(http.HandlerFunc(adminH.Payments)))
	mux.Handle("GET /admin/delivery-proofs", adminH.RequireAuth(http.HandlerFunc(adminH.DeliveryProofsList)))
	mux.Handle("GET /admin/delivery-proofs/{id}", adminH.RequireAuth(http.HandlerFunc(adminH.DeliveryProofDetail)))
	mux.Handle("GET /admin/delivery-proofs/{id}/export.json", adminH.RequireAuth(http.HandlerFunc(adminH.DeliveryProofExportJSON)))
	mux.Handle("GET /admin/delivery-proofs/{id}/print", adminH.RequireAuth(http.HandlerFunc(adminH.DeliveryProofPrint)))
	mux.Handle("GET /admin/mail", adminH.RequireAuth(http.HandlerFunc(adminH.MailGet)))
	mux.Handle("POST /admin/mail", adminH.RequireAuth(http.HandlerFunc(adminH.MailPost)))
	mux.Handle("GET /admin/users", adminH.RequireAuth(http.HandlerFunc(adminH.Users)))
	mux.Handle("GET /admin/users/{id}", adminH.RequireAuth(http.HandlerFunc(adminH.UserDetail)))
	mux.Handle("GET /admin/users/{id}/trainings/{trainingID}", adminH.RequireAuth(http.HandlerFunc(adminH.UserTraining)))
	mux.Handle("POST /admin/users/{id}/sessions/{sessionID}/revoke", adminH.RequireAuth(http.HandlerFunc(adminH.RevokeUserSession)))
	mux.Handle("POST /admin/users/{id}/sessions/revoke-device", adminH.RequireAuth(http.HandlerFunc(adminH.RevokeUserDeviceSessions)))
	mux.Handle("POST /admin/users/{id}/sessions/revoke-all", adminH.RequireAuth(http.HandlerFunc(adminH.RevokeUserSessions)))
	mux.Handle("POST /admin/users/{id}/access", adminH.RequireAuth(http.HandlerFunc(adminH.UserAccessPost)))
	mux.Handle("POST /admin/users/{id}/wipe", adminH.RequireAuth(http.HandlerFunc(adminH.UserWipe)))
	mux.Handle("POST /admin/users/{id}/delete", adminH.RequireAuth(http.HandlerFunc(adminH.UserDelete)))
	mux.Handle("GET /admin/security", adminH.RequireAuth(http.HandlerFunc(adminH.Security)))
	mux.Handle("POST /admin/entitlements", adminH.RequireAuth(http.HandlerFunc(adminH.EntitlementGrant)))
	mux.Handle("POST /admin/entitlements/{id}/revoke", adminH.RequireAuth(http.HandlerFunc(adminH.EntitlementRevoke)))
	mux.Handle("GET /admin/products", adminH.RequireAuth(http.HandlerFunc(adminH.ProductsGet)))
	mux.Handle("POST /admin/products", adminH.RequireAuth(http.HandlerFunc(adminH.ProductCreate)))
	mux.Handle("GET /admin/products/{id}", adminH.RequireAuth(http.HandlerFunc(adminH.ProductDetail)))
	mux.Handle("GET /admin/products/{id}/preview", adminH.RequireAuth(http.HandlerFunc(adminH.ProductPreview)))
	mux.Handle("GET /admin/products/{id}/plan-view", adminH.RequireAuth(http.HandlerFunc(adminH.ProductPlanView)))
	mux.Handle("POST /admin/products/{id}/plan-view", adminH.RequireAuth(http.HandlerFunc(adminH.ProductPlanView)))
	mux.Handle("POST /admin/products/{id}", adminH.RequireAuth(http.HandlerFunc(adminH.ProductUpdate)))
	mux.Handle("GET /admin/products/store-skus", adminH.RequireAuth(http.HandlerFunc(adminH.ProductStoreSKUs)))
	if planPreview, err := admin.PlanPreviewFileServer(); err != nil {
		log.Warn("admin plan preview static unavailable", "err", err)
	} else {
		// Public static shell; parent admin page sends plan JSON via postMessage.
		mux.Handle("GET /admin/plan-preview/", planPreview)
		mux.Handle("GET /admin/plan-preview", http.RedirectHandler("/admin/plan-preview/", http.StatusPermanentRedirect))
	}
	mux.Handle("GET /admin/access", adminH.RequireAuth(http.HandlerFunc(adminH.AccessGet)))
	mux.Handle("POST /admin/access", adminH.RequireAuth(http.HandlerFunc(adminH.AccessPost)))
	mux.Handle("GET /admin/app-versions", adminH.RequireAuth(http.HandlerFunc(adminH.AppVersionsGet)))
	mux.Handle("GET /admin/app-versions/{platform}", adminH.RequireAuth(http.HandlerFunc(adminH.AppVersionsGet)))
	mux.Handle("POST /admin/app-versions", adminH.RequireAuth(http.HandlerFunc(adminH.AppVersionsPost)))
	mux.Handle("GET /admin/api-debug-logs", adminH.RequireAuth(http.HandlerFunc(adminH.APIDebugLogs)))
	mux.Handle("GET /admin/api-debug-logs/{id}", adminH.RequireAuth(http.HandlerFunc(adminH.APIDebugLogDetail)))
	mux.Handle("GET /admin/api-debug-logs/{id}/entries/{index}", adminH.RequireAuth(http.HandlerFunc(adminH.APIDebugLogEntryDetail)))
	mux.Handle("POST /admin/api-debug-logs/{id}/delete", adminH.RequireAuth(http.HandlerFunc(adminH.APIDebugLogDelete)))

	var handler http.Handler = mux
	handler = appupdate.Middleware(updateSvc)(handler)
	handler = httpapi.AppHeaders(handler)
	handler = httpapi.Logging(log)(handler)
	handler = httpapi.Recover(log)(handler)
	handler = httpapi.RequestID(handler)

	srv := &http.Server{Addr: cfg.HTTPAddr, Handler: handler, ReadHeaderTimeout: 5 * time.Second}
	go func() {
		log.Info("listening", "addr", cfg.HTTPAddr, "env", cfg.Environment)
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Error("serve", "err", err)
			os.Exit(1)
		}
	}()
	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGINT, syscall.SIGTERM)
	<-stop
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	return srv.Shutdown(ctx)
}
