package passbolt

import (
	"bufio"
	"log/slog"
	"os"
	"strings"

	"github.com/joho/godotenv"
)

type Client struct {
	address    string
	password   string
	privateKey string
}

func NewClient() (*Client, error) {
	if err := godotenv.Load(".env"); err != nil {
		slog.Warn(".env file is not found! Using the cli arguments...")

		return &Client{address: "", password: "", privateKey: ""}, err
	}

	return &Client{
		address:    os.Getenv("PASSBOLT_ADDRESS"),
		password:   os.Getenv("PASSBOLT_PASSWORD"),
		privateKey: readFileByPath(os.Getenv("PASSBOLT_PRIVATE_KEY")),
	}, nil

}

func (c *Client) SetAddress(address string) {
	c.address = address
}

func (c *Client) SetPassword(password string) {
	c.password = password
}

func (c *Client) SetPrivateKey(privateKey string) {
	c.privateKey = readFileByPath(os.Getenv("PASSBOLT_PRIVATE_KEY"))
}

func (c *Client) GetAddress() string {
	return c.address
}

func (c *Client) GetPassword() string {
	return c.password
}

func (c *Client) GetPrivateKey() string {
	return c.privateKey
}

func readFileByPath(path string) string {
	file, err := os.Open(path)
	if err != nil {
		slog.Error("Path: " + path + " is wrong!\nException: " + err.Error())
		os.Exit(1)
	}

	var sb strings.Builder
	for scanner := bufio.NewScanner(file); scanner.Scan(); {
		sb.WriteString(scanner.Text())
		sb.WriteByte('\n')
	}
	return sb.String()
}
