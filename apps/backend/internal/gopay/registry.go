package gopay

import "fmt"

// Registry holds separate API clients (and OAuth caches) per environment.
type Registry struct {
	production *Client
	sandbox    *Client
}

func NewRegistry(production, sandbox Credentials) *Registry {
	var r Registry
	if production.complete() {
		r.production = ClientFor(Production, production)
	}
	if sandbox.complete() {
		r.sandbox = ClientFor(Sandbox, sandbox)
	}
	return &r
}

func (r *Registry) Client(env Environment) (*Client, error) {
	if r == nil {
		return nil, fmt.Errorf("gopay not configured")
	}
	switch env {
	case Production:
		if r.production == nil || !r.production.Enabled() {
			return nil, fmt.Errorf("gopay production not configured")
		}
		return r.production, nil
	case Sandbox:
		if r.sandbox == nil || !r.sandbox.Enabled() {
			return nil, fmt.Errorf("gopay sandbox not configured")
		}
		return r.sandbox, nil
	default:
		return nil, fmt.Errorf("invalid gopay environment")
	}
}

func (r *Registry) ProductionConfigured() bool {
	return r != nil && r.production != nil && r.production.Enabled()
}

func (r *Registry) SandboxConfigured() bool {
	return r != nil && r.sandbox != nil && r.sandbox.Enabled()
}

func (r *Registry) EmbedJS(env Environment) string {
	return EndpointsFor(env).EmbedJS
}