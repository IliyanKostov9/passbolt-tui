package ui

import (
	client "github.com/IliyanKostov9/passbolt-tui/src/passbolt"
	tui "github.com/grindlemire/go-tui"
)

type configure struct {
	address    *tui.State[string]
	password   *tui.State[string]
	privateKey *tui.State[string]
}

func Passbolt() *configure {
	var configureState configure

	passbolt, err := (client.NewClient())
	if err != nil {
		configureState = configure{
			address:    tui.NewState(passbolt.GetAddress()),
			password:   tui.NewState(passbolt.GetPassword()),
			privateKey: tui.NewState(passbolt.GetPrivateKey()),
		}
	} else {
		configureState = configure{
			address:    tui.NewState(""),
			password:   tui.NewState(""),
			privateKey: tui.NewState(""),
		}
	}

	addressInput := tui.NewInput(
		tui.WithInputWidth(30),
		tui.WithInputBorder(tui.BorderRounded),
		tui.WithInputPlaceholder("Type your address here..."),
		tui.WithInputOnSubmit(func(address string) {
			passbolt.SetAddress(address)
		}),
	)
	passwordInput := tui.NewInput(
		tui.WithInputWidth(30),
		tui.WithInputBorder(tui.BorderRounded),
		tui.WithInputPlaceholder("Type your password here..."),
		tui.WithInputOnSubmit(func(password string) {
			passbolt.SetPassword(password)
		}),
	)
	privateKeyInput := tui.NewInput(
		tui.WithInputWidth(30),
		tui.WithInputBorder(tui.BorderRounded),
		tui.WithInputPlaceholder("Either type the path to the private key or paste it here..."),
		tui.WithInputOnSubmit(func(privateKey string) {
			passbolt.SetPrivateKey(privateKey)
		}),
	)

	return &configureState
}

func (configure *configure) KeyMap() tui.KeyMap {
	return tui.KeyMap{
		tui.On(tui.KeyEscape, func(ke tui.KeyEvent) { ke.App().Stop() }),
	}
}

func (configure *configure) Watchers() []tui.Watcher {
	return []tui.Watcher{}
}

templ (configure *configure) Render() {
	<div class="flex-col items-center justify-center h-full">
		<div class="border-rounded border-cyan p-2 gap-1 flex-col items-center">
			<span class="text-cyan font-bold">Passbolt TUI</span>
			<br />
		</div>
	</div>
}
