package iap

import (
	"crypto/ecdsa"
	"crypto/sha256"
	"crypto/x509"
	_ "embed"
	"encoding/base64"
	"encoding/json"
	"encoding/pem"
	"errors"
	"fmt"
	"math/big"
	"strings"
	"sync"
	"time"
)

//go:embed apple_root_ca_g3.pem
var appleRootCAG3PEM []byte

const (
	appleReceiptSigningOID   = "1.2.840.113635.100.6.11.1"
	appleWWDRIntermediateOID = "1.2.840.113635.100.6.2.1"
)

// AppleJWSVerifier checks App Store JWS payloads against a trusted root.
type AppleJWSVerifier struct {
	Roots           *x509.CertPool
	RequireAppleOID bool
	Now             func() time.Time
}

type jwsHeader struct {
	Alg string   `json:"alg"`
	X5c []string `json:"x5c"`
}

var (
	appleRootOnce sync.Once
	appleRootPool *x509.CertPool
	appleRootErr  error
)

func appleRootCAPool() (*x509.CertPool, error) {
	appleRootOnce.Do(func() {
		block, _ := pem.Decode(appleRootCAG3PEM)
		if block == nil {
			appleRootErr = errors.New("apple root ca pem is invalid")
			return
		}
		cert, err := x509.ParseCertificate(block.Bytes)
		if err != nil {
			appleRootErr = err
			return
		}
		pool := x509.NewCertPool()
		pool.AddCert(cert)
		appleRootPool = pool
	})
	return appleRootPool, appleRootErr
}

// ProductionAppleVerifier trusts Apple Root CA - G3 and requires Apple OIDs.
func ProductionAppleVerifier() (*AppleJWSVerifier, error) {
	pool, err := appleRootCAPool()
	if err != nil {
		return nil, err
	}
	return &AppleJWSVerifier{Roots: pool, RequireAppleOID: true}, nil
}

func (v *AppleJWSVerifier) now() time.Time {
	if v != nil && v.Now != nil {
		return v.Now().UTC()
	}
	return time.Now().UTC()
}

// VerifyAndDecode validates the JWS signature and certificate chain, then unmarshals the payload.
func (v *AppleJWSVerifier) VerifyAndDecode(compact string, dest any) error {
	if v == nil || v.Roots == nil {
		return errors.New("apple jws verifier unavailable")
	}
	parts := strings.Split(strings.TrimSpace(compact), ".")
	if len(parts) != 3 {
		return errors.New("apple jws is malformed")
	}
	headerJSON, err := base64.RawURLEncoding.DecodeString(parts[0])
	if err != nil {
		return errors.New("apple jws header is malformed")
	}
	var header jwsHeader
	if err := json.Unmarshal(headerJSON, &header); err != nil {
		return errors.New("apple jws header is malformed")
	}
	if header.Alg != "ES256" {
		return errors.New("apple jws algorithm is not ES256")
	}
	if len(header.X5c) < 2 {
		return errors.New("apple jws certificate chain is missing")
	}
	certs := make([]*x509.Certificate, 0, len(header.X5c))
	for _, encoded := range header.X5c {
		der, err := base64.StdEncoding.DecodeString(encoded)
		if err != nil {
			return errors.New("apple jws certificate is malformed")
		}
		cert, err := x509.ParseCertificate(der)
		if err != nil {
			return errors.New("apple jws certificate is malformed")
		}
		certs = append(certs, cert)
	}
	leaf := certs[0]
	intermediates := x509.NewCertPool()
	for _, cert := range certs[1:] {
		intermediates.AddCert(cert)
	}
	if v.RequireAppleOID {
		if !certificateHasOID(leaf, appleReceiptSigningOID) {
			return errors.New("apple jws leaf certificate is not an App Store signer")
		}
		if !certificateHasOID(certs[1], appleWWDRIntermediateOID) {
			return errors.New("apple jws intermediate certificate is not WWDR")
		}
	}
	if _, err := leaf.Verify(x509.VerifyOptions{
		Roots:         v.Roots,
		Intermediates: intermediates,
		CurrentTime:   v.now(),
		KeyUsages:     []x509.ExtKeyUsage{x509.ExtKeyUsageAny},
	}); err != nil {
		return fmt.Errorf("apple jws certificate chain: %w", err)
	}
	pub, ok := leaf.PublicKey.(*ecdsa.PublicKey)
	if !ok {
		return errors.New("apple jws leaf key is not ECDSA")
	}
	sig, err := base64.RawURLEncoding.DecodeString(parts[2])
	if err != nil || len(sig) != 64 {
		return errors.New("apple jws signature is malformed")
	}
	sum := sha256.Sum256([]byte(parts[0] + "." + parts[1]))
	r := new(big.Int).SetBytes(sig[:32])
	s := new(big.Int).SetBytes(sig[32:])
	if !ecdsa.Verify(pub, sum[:], r, s) {
		return errors.New("apple jws signature is invalid")
	}
	payload, err := base64.RawURLEncoding.DecodeString(parts[1])
	if err != nil {
		return errors.New("apple jws payload is malformed")
	}
	if dest == nil {
		return nil
	}
	if err := json.Unmarshal(payload, dest); err != nil {
		return errors.New("apple jws payload is malformed")
	}
	return nil
}

func certificateHasOID(cert *x509.Certificate, oid string) bool {
	if cert == nil {
		return false
	}
	for _, ext := range cert.Extensions {
		if ext.Id.String() == oid {
			return true
		}
	}
	return false
}
