package paymentsettings

import (
	"testing"

	"fitness_challenge/backend/internal/gopay"
)

func TestCreateEnvironmentFlagOffAlwaysProduction(t *testing.T) {
	s := NewTestService(false, gopay.Sandbox)
	env, err := s.CreateEnvironment(true)
	if err != nil || env != gopay.Production {
		t.Fatalf("got %v %v", env, err)
	}
}

func TestCreateEnvironmentFlagOnSandbox(t *testing.T) {
	s := NewTestService(true, gopay.Sandbox)
	env, err := s.CreateEnvironment(true)
	if err != nil || env != gopay.Sandbox {
		t.Fatalf("got %v %v", env, err)
	}
}

func TestCreateEnvironmentFlagOnWithoutCredsFallsBack(t *testing.T) {
	s := NewTestService(true, gopay.Sandbox)
	env, err := s.CreateEnvironment(false)
	if err != nil || env != gopay.Production {
		t.Fatalf("got %v %v", env, err)
	}
}