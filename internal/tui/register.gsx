package tui

import (
	"github.com/IliyanKostov9/passbolt-tui/internal/passbolt"
	tui "github.com/grindlemire/go-tui"
)

type submitBtn struct {
	reference *tui.Ref
	status    *tui.State[string]
	focused   *tui.State[bool]
}

type formRegister struct {
	submitBtn  submitBtn
	address    *tui.State[string]
	password   *tui.State[string]
	privateKey *tui.State[string]
}

func Init() *formRegister {
	client, _ := passbolt.NewClient()

	return &formRegister{
		submitBtn: submitBtn{
			reference: tui.NewRef(),
			status:    tui.NewState("[Submit]"),
			focused:   tui.NewState(false),
		},
		address:    tui.NewState(client.GetAddress()),
		password:   tui.NewState(client.GetPassword()),
		privateKey: tui.NewState(client.GetPrivateKey()),
	}
}

func (form *formRegister) submit() {
	if el := form.submitBtn.reference.El(); el != nil {
		form.submitBtn.status.Set("Submitted!")
	}
}

func (form *formRegister) submitLabel() string {
	if form.submitBtn.focused.Get() {
		return "[Submit]"
	}
	return "Submitted!"
}

func (form *formRegister) KeyMap() tui.KeyMap {
	return tui.KeyMap{
		tui.On(tui.KeyEscape, func(ke tui.KeyEvent) { ke.App().Stop() }),
		tui.On(tui.KeyCtrlJ, func(ke tui.KeyEvent) { ke.App().FocusPrev() }),
		tui.On(tui.KeyCtrlK, func(ke tui.KeyEvent) { ke.App().FocusNext() }),
	}
}

func (form *formRegister) Watchers() []tui.Watcher {
	return []tui.Watcher{}
}

templ (form *formRegister) Render() {
	<div class="flex-col items-center justify-center h-full">
		<div class="border-rounded border-cyan p-2 gap-1 flex-col items-center">
			<span class="text-cyan font-bold">Passbolt TUI</span>
			<input value={form.address} width={30} border={tui.BorderRounded} autoFocus={true} placeholder="Type your address" onChange={func(text string) {form.address.Set(text)}} />
			<input value={form.password} width={30} border={tui.BorderRounded} autoFocus={true} placeholder="Type your password..." onChange={func(text string) {form.password.Set(text)}} />
			<button
				ref={form.submitBtn.reference}
				onActivate={form.submit}
				// onFocus={func () {return "<span class='text-[#ff6600]'>Submit</span>"}}
				// onBlur={func() {return "Submit"}}
			>{form.submitLabel()}</button>
			<br />
		</div>
	</div>
}
