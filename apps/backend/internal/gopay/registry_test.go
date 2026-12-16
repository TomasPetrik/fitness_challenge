package gopay

import (
	"strings"
	"testing"
)

func TestRegistryNeverCrossesHosts(t *testing.T) {
	reg := NewRegistry(Credentials{GoID: "1", ClientID: "p", ClientSecret: "s"}, Credentials{GoID: "2", ClientID: "sb", ClientSecret: "s2"})
	prod, err := reg.Client(Production)
	if err != nil {
		t.Fatal(err)
	}
	sand, err := reg.Client(Sandbox)
	if err != nil {
		t.Fatal(err)
	}
	if strings.Contains(prod.GatewayURL, "sandbox") {
		t.Fatal("production client must not use sandbox gateway")
	}
	if strings.Contains(sand.GatewayURL, "gate.gopay.cz") {
		t.Fatal("sandbox client must not use production gateway")
	}
	if prod.GatewayURL == sand.GatewayURL {
		t.Fatal("clients must differ")
	}
}

func TestEndpointsFor(t *testing.T) {
	if EndpointsFor(Production).APIBase != productionAPI {
		t.Fatal("production api")
	}
	if EndpointsFor(Sandbox).EmbedJS != sandboxEmbed {
		t.Fatal("sandbox embed")
	}
}