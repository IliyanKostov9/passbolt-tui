package tui

import (
	"fmt"
	tui "github.com/grindlemire/go-tui"
)

type formRegister struct {
	submitBtn  *tui.Ref
	address    *tui.State[string]
	password   *tui.State[string]
	privateKey *tui.State[string]
}

func Init() *formRegister {
	return &formRegister{
		submitBtn:  tui.NewRef(),
		address:    tui.NewState(""),
		password:   tui.NewState(""),
		privateKey: tui.NewState(""),
	}
}

func (form *formRegister) submit() {
	fmt.Print("OK: " + form.address.Get())
}

func (form *formRegister) KeyMap() tui.KeyMap {
	return tui.KeyMap{
		tui.On(tui.KeyEscape, func(ke tui.KeyEvent) { ke.App().Stop() }),
	}
}

func (form *formRegister) Watchers() []tui.Watcher {
	return []tui.Watcher{}
}

templ (form *formRegister) Render() {
	<div class="flex-col items-center justify-center h-full">
		<div class="border-rounded border-cyan p-2 gap-1 flex-col items-center">
			<span class="text-cyan font-bold">Passbolt TUI</span>
			<input value={form.address} width={30} border={tui.BorderRounded} autoFocus={true} placeholder="Type your address" onSubmit={func(string) {form.submit()}} />
			<input value={form.password} width={30} border={tui.BorderRounded} autoFocus={true} placeholder="Type your password..." onSubmit={func(string) {form.submit()}} />
			<button ref={form.submitBtn}>Submit</button>
			<br />
		</div>
	</div>
}
