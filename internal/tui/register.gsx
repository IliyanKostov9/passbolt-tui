package tui

import (
	"log/slog"
	passbolt "github.com/IliyanKostov9/passbolt-tui/internal/passbolt"
	tui "github.com/grindlemire/go-tui"
)

type registerApp struct {
	submitted      *tui.State[bool]
	loginSuccesful *tui.State[bool]
	submitFocused  *tui.State[bool]
	address        *tui.State[string]
	password       *tui.State[string]
	privateKey     *tui.State[string]
	client         *passbolt.Client
}

func Register() *registerApp {
	client, _ := passbolt.NewClient()

	return &registerApp{
		submitted:      tui.NewState(false),
		loginSuccesful: tui.NewState(false),
		submitFocused:  tui.NewState(false),
		address:        tui.NewState(client.GetAddress()),
		password:       tui.NewState(client.GetPassword()),
		privateKey:     tui.NewState(client.GetPrivateKey()),
		client:         client,
	}
}

func (form *registerApp) submit() {
	if form.address.Get() != "" && form.password.Get() != "" && form.privateKey.Get() != "" {
		return
	}
	form.client = &passbolt.NewClientWithCredentials(form.address, form.password, form.privateKey)

	if form.client.Login() {
		slog.Info("Login succesful!")
		form.submitted.Set(true)
		form.loginSuccesful.Set(true)
	} else {
		slog.Info("Login failed!")
		form.loginSuccesful.Set(false)
	}

}

func (form *registerApp) KeyMap() tui.KeyMap {
	return tui.KeyMap{
		tui.On(tui.KeyEscape, func(ke tui.KeyEvent) { ke.App().Stop() }),
		tui.OnPreemptStop(tui.Rune('j').Alt(), func(ke tui.KeyEvent) { ke.App().FocusPrev() }),
		tui.OnPreemptStop(tui.Rune('k').Alt(), func(ke tui.KeyEvent) { ke.App().FocusNext() }),
	}
}

templ (form *registerApp) Render() {
	<div class="flex-col items-center justify-center h-full">
		<span class="text-cyan font-bold">{"Passbolt TUI (by Iliyan Kostov)"}</span>
		if form.loginSuccesful.Get() {
			<div class="border-rounded border-cyan p-2 gap-1 flex-col items-center">
				<p>Logged in!</p>
			</div>
		} else {
			<div class="flex-col gap-1 p-2 w-40">
				<div class="flex-col">
					<span class="text-cyan font-bold">Address</span>
					<input value={form.address} width={30} border={tui.BorderRounded} focusColor={tui.BrightGreen} autoFocus={true} placeholder="Type your address" onChange={func(text string) {form.address.Set(text)}} />
				</div>
				<div class="flex-col">
					<span class="text-cyan font-bold">Password</span>
					<input value={form.password} width={30} border={tui.BorderRounded} focusColor={tui.BrightGreen} autoFocus={true} placeholder="Type your password..." onChange={func(text string) {form.password.Set(text)}} />
				</div>
				<div class="flex-col">
					<span class="text-cyan font-bold">Private key</span>
					<textarea value={form.privateKey} width={40} maxHeight={6} border={tui.BorderRounded} placeholder="Either paste the contents of the private key or define the path" focusColor={tui.BrightGreen} onSubmit={func(text string) {form.privateKey.Set(text)}} />
				</div>
				<div class="flex justify-center gap-1 pt-1">
					<button
						class="font-bold"
						onActivate={form.submit}
						focusColor={tui.BrightGreen}
						onFocus={func() {form.submitFocused.Set(true)}}
						onBlur={func() {form.submitFocused.Set(false)}}
					>
						if form.submitFocused.Get() {
							<span class="text-green font-bold">[Submit]</span>
						} else {
							{"[Submit]"}
						}
					</button>
				</div>
			</div>
			@HelperBar()
		}
	</div>
}

templ HelperBar() {
	<div class="w-full px-1 gap-2 shrink-0 flex-row justify-center">
		<span class="font-bold text-magenta">Alt+J</span>
		<span>Previous</span>

		<span class="font-bold text-magenta">Alt+K</span>
		<span>Next</span>

		<span class="font-bold text-magenta">Enter</span>
		<span>Submit</span>

		<span class="font-bold text-magenta">Esc</span>
		<span>Quit</span>
	</div>
}
