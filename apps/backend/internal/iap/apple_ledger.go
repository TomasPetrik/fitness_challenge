package iap

import (
	"context"
	"sync"
	"time"

	"fitness_challenge/backend/internal/entitlement"
)

// AppleProduct is a catalog row sold on the App Store.
type AppleProduct struct {
	CatalogID       string
	Kind            string
	AppleProductID  string
	IncludesPremium bool
}

// RecordedAppleTx is the durable Apple transaction snapshot.
type RecordedAppleTx struct {
	UserID                string
	TransactionID         string
	OriginalTransactionID string
	CatalogProductID      string
	AppleProductID        string
	ProductType           string
	Environment           string
	BundleID              string
	AppAccountToken       string
	PurchaseAt            time.Time
	ExpiresAt             *time.Time
	RevokedAt             *time.Time
	SignedAt              time.Time
	Status                string
}

type RecordedAppleSub struct {
	OriginalTransactionID string
	UserID                string
	CatalogProductID      string
	AppleProductID        string
	Environment           string
	Status                string
	AutoRenew             bool
	StartedAt             time.Time
	ExpiresAt             *time.Time
	LastSignedAt          time.Time
	LastTransactionID     string
}

// AppleLedger stores Apple purchases independently from web GoPay orders.
type AppleLedger interface {
	ProductByCatalogID(ctx context.Context, catalogID string) (AppleProduct, error)
	ProductByAppleID(ctx context.Context, appleProductID string) (AppleProduct, error)
	UserIDByAccountToken(ctx context.Context, token string) (string, error)
	EmailByUserID(ctx context.Context, userID string) (string, error)
	OwnerByOriginal(ctx context.Context, originalTransactionID string) (string, error)
	BeginNotification(ctx context.Context, uuid, nType, subtype, original, env string, signedAt *time.Time) (alreadyProcessed bool, err error)
	FinishNotification(ctx context.Context, uuid, status string) error
	SaveTransaction(ctx context.Context, tx RecordedAppleTx) error
	LoadSubscription(ctx context.Context, originalTransactionID string) (RecordedAppleSub, bool, error)
	SaveSubscription(ctx context.Context, sub RecordedAppleSub) error
	LockOriginal(originalTransactionID string) func()
}

// EntitlementWriter grants and closes store entitlements.
type EntitlementWriter interface {
	ForUser(ctx context.Context, userID string) (entitlement.Summary, error)
	ActiveOwnerForRef(ctx context.Context, source, ref string) (string, error)
	UpsertStore(ctx context.Context, in entitlement.Grant) error
	CloseStoreRef(ctx context.Context, source, ref, status string) error
}

type entitlementAdapter struct {
	svc *entitlement.Service
}

// EntitlementAdapter exposes the SQL entitlement service to Apple purchase processing.
func EntitlementAdapter(svc *entitlement.Service) EntitlementWriter {
	return entitlementAdapter{svc: svc}
}

func (a entitlementAdapter) ForUser(ctx context.Context, userID string) (entitlement.Summary, error) {
	return a.svc.ForUser(ctx, userID)
}
func (a entitlementAdapter) ActiveOwnerForRef(ctx context.Context, source, ref string) (string, error) {
	return a.svc.ActiveOwnerForRef(ctx, source, ref)
}
func (a entitlementAdapter) UpsertStore(ctx context.Context, in entitlement.Grant) error {
	return a.svc.UpsertStore(ctx, in)
}
func (a entitlementAdapter) CloseStoreRef(ctx context.Context, source, ref, status string) error {
	return a.svc.CloseStoreRef(ctx, source, ref, status)
}

// MemoryLedger is an in-process Apple ledger used by unit tests.
type MemoryLedger struct {
	mu            sync.Mutex
	locks         map[string]*sync.Mutex
	Products      map[string]AppleProduct
	Users         map[string]string // userID -> email
	Tokens        map[string]string // appAccountToken -> userID
	Owners        map[string]string // original -> userID
	Notifications map[string]string
	Transactions  map[string]RecordedAppleTx
	Subscriptions map[string]RecordedAppleSub
	Grants        map[string]memoryGrant
}

type memoryGrant struct {
	UserID     string
	Type       string
	ProductID  string
	ValidUntil *time.Time
	Status     string
	Source     string
	Ref        string
}

func NewMemoryLedger() *MemoryLedger {
	return &MemoryLedger{
		locks:         map[string]*sync.Mutex{},
		Products:      map[string]AppleProduct{},
		Users:         map[string]string{},
		Tokens:        map[string]string{},
		Owners:        map[string]string{},
		Notifications: map[string]string{},
		Transactions:  map[string]RecordedAppleTx{},
		Subscriptions: map[string]RecordedAppleSub{},
		Grants:        map[string]memoryGrant{},
	}
}

func (m *MemoryLedger) LockOriginal(originalTransactionID string) func() {
	m.mu.Lock()
	lock, ok := m.locks[originalTransactionID]
	if !ok {
		lock = &sync.Mutex{}
		m.locks[originalTransactionID] = lock
	}
	m.mu.Unlock()
	lock.Lock()
	return lock.Unlock
}

func (m *MemoryLedger) ProductByCatalogID(_ context.Context, catalogID string) (AppleProduct, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	for _, product := range m.Products {
		if product.CatalogID == catalogID {
			return product, nil
		}
	}
	return AppleProduct{}, errProductNotFound
}

func (m *MemoryLedger) ProductByAppleID(_ context.Context, appleProductID string) (AppleProduct, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	product, ok := m.Products[appleProductID]
	if !ok {
		return AppleProduct{}, errProductNotFound
	}
	return product, nil
}

func (m *MemoryLedger) UserIDByAccountToken(_ context.Context, token string) (string, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	return m.Tokens[token], nil
}

func (m *MemoryLedger) EmailByUserID(_ context.Context, userID string) (string, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	email := m.Users[userID]
	if email == "" {
		return "", errAccountEmailNotFound
	}
	return email, nil
}

func (m *MemoryLedger) OwnerByOriginal(_ context.Context, originalTransactionID string) (string, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	return m.Owners[originalTransactionID], nil
}

func (m *MemoryLedger) BeginNotification(_ context.Context, uuid, _, _, _, _ string, _ *time.Time) (bool, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if status, ok := m.Notifications[uuid]; ok && status == "processed" {
		return true, nil
	}
	m.Notifications[uuid] = "pending"
	return false, nil
}

func (m *MemoryLedger) FinishNotification(_ context.Context, uuid, status string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.Notifications[uuid] = status
	return nil
}

func (m *MemoryLedger) SaveTransaction(_ context.Context, tx RecordedAppleTx) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.Transactions[tx.TransactionID] = tx
	if tx.UserID != "" {
		m.Owners[tx.OriginalTransactionID] = tx.UserID
	}
	return nil
}

func (m *MemoryLedger) LoadSubscription(_ context.Context, originalTransactionID string) (RecordedAppleSub, bool, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	sub, ok := m.Subscriptions[originalTransactionID]
	return sub, ok, nil
}

func (m *MemoryLedger) SaveSubscription(_ context.Context, sub RecordedAppleSub) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.Subscriptions[sub.OriginalTransactionID] = sub
	if sub.UserID != "" {
		m.Owners[sub.OriginalTransactionID] = sub.UserID
	}
	return nil
}

func (m *MemoryLedger) ForUser(_ context.Context, userID string) (entitlement.Summary, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	now := time.Now().UTC()
	rows := []entitlement.Row{}
	for _, grant := range m.Grants {
		if grant.UserID != userID {
			continue
		}
		row := entitlement.Row{
			Type: grant.Type, Status: grant.Status, Until: grant.ValidUntil, ProductID: grant.ProductID,
		}
		if product, ok := productByCatalog(m.Products, grant.ProductID); ok {
			row.Name = product.AppleProductID
			row.IncludesPremium = product.IncludesPremium
		}
		rows = append(rows, row)
	}
	return entitlement.Summarize(rows, now), nil
}

func productByCatalog(products map[string]AppleProduct, catalogID string) (AppleProduct, bool) {
	for _, product := range products {
		if product.CatalogID == catalogID {
			return product, true
		}
	}
	return AppleProduct{}, false
}

func (m *MemoryLedger) ActiveOwnerForRef(_ context.Context, source, ref string) (string, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	grant, ok := m.Grants[source+"|"+ref]
	if !ok || grant.Status != "active" {
		return "", nil
	}
	return grant.UserID, nil
}

func (m *MemoryLedger) UpsertStore(_ context.Context, in entitlement.Grant) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	userID := ""
	for id, email := range m.Users {
		if email == in.Email {
			userID = id
			break
		}
	}
	m.Grants[in.Source+"|"+in.ExternalRef] = memoryGrant{
		UserID: userID, Type: in.Type, ProductID: in.ProductID,
		ValidUntil: in.ValidUntil, Status: "active", Source: in.Source, Ref: in.ExternalRef,
	}
	return nil
}

func (m *MemoryLedger) CloseStoreRef(_ context.Context, source, ref, status string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	for key, grant := range m.Grants {
		if grant.Source != source || grant.Status != "active" {
			continue
		}
		if grant.Ref == ref || (len(grant.Ref) > len(ref) && grant.Ref[:len(ref)+1] == ref+":") {
			grant.Status = status
			m.Grants[key] = grant
		}
	}
	return nil
}
