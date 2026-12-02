package auth

import (
	"crypto/rand"
	"crypto/subtle"
	"encoding/base64"
	"strings"

	"golang.org/x/crypto/argon2"
)

const (
	passwordTime    = 3
	passwordMemory  = 64 * 1024
	passwordThreads = 4
	passwordKeyLen  = 32

	otpTime    = 1
	otpMemory  = 16 * 1024
	otpThreads = 1
	otpKeyLen  = 32
)

func HashPassword(password string) (string, error) {
	return hashSecret(password, passwordTime, passwordMemory, passwordThreads, passwordKeyLen)
}

func VerifyPassword(encoded, password string) bool {
	return verifySecret(encoded, password, passwordTime, passwordMemory, passwordThreads, passwordKeyLen)
}

func HashCode(code string) (string, error) {
	return hashSecret(code, otpTime, otpMemory, otpThreads, otpKeyLen)
}

func VerifyCode(encoded, code string) bool {
	return verifySecret(encoded, code, otpTime, otpMemory, otpThreads, otpKeyLen)
}

func hashSecret(secret string, time, memory uint32, threads uint8, keyLen uint32) (string, error) {
	salt := make([]byte, 16)
	if _, err := rand.Read(salt); err != nil {
		return "", err
	}
	sum := argon2.IDKey([]byte(secret), salt, time, memory, threads, keyLen)
	return "argon2id$" + base64.RawStdEncoding.EncodeToString(salt) + "$" + base64.RawStdEncoding.EncodeToString(sum), nil
}

func verifySecret(encoded, secret string, time, memory uint32, threads uint8, keyLen uint32) bool {
	parts := strings.Split(encoded, "$")
	if len(parts) != 3 || parts[0] != "argon2id" {
		return false
	}
	salt, err1 := base64.RawStdEncoding.DecodeString(parts[1])
	want, err2 := base64.RawStdEncoding.DecodeString(parts[2])
	if err1 != nil || err2 != nil {
		return false
	}
	got := argon2.IDKey([]byte(secret), salt, time, memory, threads, keyLen)
	if len(got) != len(want) {
		return false
	}
	return subtle.ConstantTimeCompare(got, want) == 1
}
