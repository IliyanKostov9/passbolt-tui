package tui

import (
	passbolt "github.com/IliyanKostov9/passbolt-tui/internal/passbolt"
	tui "github.com/grindlemire/go-tui"
)

const (
	loginSuccessMsg = "Login succesful!"
	loginFailedMsg  = "Login failed!"
)

type registerApp struct {
	loginMsg      *tui.State[string]
	loginBtn      *tui.Ref
	submitFocused *tui.State[bool]
	address       *tui.State[string]
	password      *tui.State[string]
	privateKey    *tui.State[string]
	client        *passbolt.Client
}

func Register() *registerApp {
	client, _ := passbolt.NewClient()

	return &registerApp{
		loginMsg:      tui.NewState(""),
		loginBtn:      tui.NewRef(),
		submitFocused: tui.NewState(false),
		address:       tui.NewState(client.GetAddress()),
		password:      tui.NewState(client.GetPassword()),
		privateKey:    tui.NewState(client.GetPrivateKey()),
		client:        client,
	}
}

// func (form *registerApp) submit() {
// 	if form.address.Get() == "" || form.password.Get() == "" || form.privateKey.Get() == "" {
// 		slog.Error("Empty fields")
// 		form.loginMsg.Set("Empty fields, please fill them up!")
// 		return
// 	}
// 	form.client = passbolt.NewClientWithCredentials(form.address.Get(), form.password.Get(), form.privateKey.Get())
//
// 	if form.client.Login() {
// 		slog.Info("Login succesful!")
// 		form.loginMsg.Set(loginSuccessMsg)
// 	} else {
// 		slog.Error("Login failed!")
// 		form.loginMsg.Set(loginFailedMsg)
// 	}
// }
func (form *registerApp) HandleMouse(me tui.MouseEvent) bool {
	return tui.HandleClicks(me,
		tui.Click(form.loginBtn, func() {
			form.loginMsg.Set("EOEOEO")
		}),
	)
}

func (form *registerApp) KeyMap() tui.KeyMap {
	return tui.KeyMap{
		tui.On(tui.KeyEscape, func(ke tui.KeyEvent) { ke.App().Stop() }),
		tui.OnPreemptStop(tui.Rune('j').Alt(), func(ke tui.KeyEvent) { ke.App().FocusPrev() }),
		tui.OnPreemptStop(tui.Rune('k').Alt(), func(ke tui.KeyEvent) { ke.App().FocusNext() }),
		tui.OnPreemptStop(tui.KeyEnter, func(ke tui.KeyEvent) {
			if form.submitFocused.Get() {
				form.loginMsg.Set("This is focused now")
			}
		}),
	}
}

templ (form *registerApp) Render() {
	<div class="flex-col items-center justify-center h-full">
		<span class="text-cyan font-bold">{"Passbolt TUI (by Iliyan Kostov)"}</span>
		if form.loginMsg.Get() == loginSuccessMsg {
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
						ref={form.loginBtn}
						class="font-bold"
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
		@StatusBanner(form.loginMsg.Get(),form.loginMsg.Get() == loginSuccessMsg)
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

templ StatusBanner(message string, success bool) {
	if message != "" {
		if success {
			<div class="w-full border-rounded border-green p-1">
				<span class="text-green font-bold">{message}</span>
			</div>
		} else {
			<div class="w-full border-rounded border-red p-1">
				<span class="text-red font-bold">{message}</span>
			</div>
		}
	} else {
		<div></div>
	}
}
