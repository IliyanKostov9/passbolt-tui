package passbolt

import (
	"bufio"
	"log/slog"
	"os"
	"strings"

	"github.com/joho/godotenv"
)

type client struct {
	address    string
	password   string
	privateKey string
}

func NewClient() (*client, error) {
	if err := godotenv.Load(".env"); err != nil {
		slog.Warn(".env file is not found! Using the cli arguments...")

		return &client{address: "", password: "", privateKey: ""}, err
	}

	return &client{
		address:    os.Getenv("PASSBOLT_ADDRESS"),
		password:   os.Getenv("PASSBOLT_PASSWORD"),
		privateKey: readFileByPath("PASSBOLT_PRIVATE_KEY"),
	}, nil

}

func (c *client) SetAddress(address string) {
	c.address = address
}

func (c *client) SetPassword(password string) {
	c.password = password
}

func (c *client) SetPrivateKey(privateKey string) {
	c.privateKey = readFileByPath(os.Getenv("PASSBOLT_PRIVATE_KEY"))
}

func (c *client) GetAddress() string {
	return c.address
}

func (c *client) GetPassword() string {
	return c.password
}

func (c *client) GetPrivateKey() string {
	return c.privateKey
}

func readFileByPath(path string) string {
	file, err := os.Open(path)
	if err != nil {
		slog.Error("Path: " + file.Name() + " is wrong!")
		os.Exit(1)
	}

	var sb strings.Builder
	for scanner := bufio.NewScanner(file); scanner.Scan(); {
		sb.WriteString(scanner.Text())
		sb.WriteByte('\n')
	}
	return sb.String()
}
