package gopay

import "fmt"

// Environment is the GoPay API realm used to create and verify a payment.
type Environment string

const (
	Production Environment = "production"
	Sandbox    Environment = "sandbox"
)

const (
	productionAPI   = "https://gate.gopay.cz/api"
	sandboxAPI      = "https://gw.sandbox.gopay.com/api"
	productionEmbed = "https://gate.gopay.cz/gp-gw/js/embed.js"
	sandboxEmbed    = "https://gw.sandbox.gopay.com/gp-gw/js/embed.js"
)

// Credentials holds merchant OAuth client credentials for one environment.
type Credentials struct {
	GoID         string
	ClientID     string
	ClientSecret string
}

func (c Credentials) complete() bool {
	return c.GoID != "" && c.ClientID != "" && c.ClientSecret != ""
}

// Endpoints lists public GoPay URLs for an environment.
type Endpoints struct {
	APIBase string
	EmbedJS string
}

func ParseEnvironment(raw string) (Environment, error) {
	switch Environment(raw) {
	case Production, Sandbox:
		return Environment(raw), nil
	default:
		return "", fmt.Errorf("invalid gopay environment")
	}
}

func EndpointsFor(env Environment) Endpoints {
	switch env {
	case Sandbox:
		return Endpoints{APIBase: sandboxAPI, EmbedJS: sandboxEmbed}
	default:
		return Endpoints{APIBase: productionAPI, EmbedJS: productionEmbed}
	}
}

func ClientFor(env Environment, creds Credentials) *Client {
	ep := EndpointsFor(env)
	return &Client{
		GatewayURL:   ep.APIBase,
		GoID:         creds.GoID,
		ClientID:     creds.ClientID,
		ClientSecret: creds.ClientSecret,
		Environment:  env,
	}
}