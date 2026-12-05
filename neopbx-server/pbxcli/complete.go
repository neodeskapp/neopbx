package pbxcli

import (
	"fmt"
	"sort"
	"strings"
)

// runCompletion prints the completion script of a shell. Every script
// asks `neopbx __complete <words>` for the candidates, so it never goes
// stale when commands are added.
func runCompletion(_ *Table, args []string, env *Env) int {
	if len(args) != 1 {
		writeMetaHelp(env.Stderr, "completion")
		return ExitUsage
	}
	script, ok := completionScripts[args[0]]
	if !ok {
		fmt.Fprintf(env.Stderr, "neopbx: no completion for %q; use bash, zsh or fish\n", args[0])
		return ExitUsage
	}
	fmt.Fprint(env.Stdout, script)
	return ExitOK
}

// completionScripts are the scripts of the shells. Each hands the words
// typed so far, the last one being the word under the cursor (maybe
// empty), to `neopbx __complete`.
var completionScripts = map[string]string{
	"bash": `# neopbx completion for bash: source <(neopbx completion bash)
_neopbx() {
    local IFS=$'\n'
    COMPREPLY=($(neopbx __complete "${COMP_WORDS[@]:1:COMP_CWORD}" 2>/dev/null))
}
complete -o default -F _neopbx neopbx
`,
	"zsh": `#compdef neopbx
# neopbx completion for zsh: neopbx completion zsh > "${fpath[1]}/_neopbx"
_neopbx() {
    local -a candidates
    candidates=("${(@f)$(neopbx __complete "${(@)words[2,CURRENT]}" 2>/dev/null)}")
    compadd -a candidates
}
compdef _neopbx neopbx
`,
	"fish": `# neopbx completion for fish: neopbx completion fish > ~/.config/fish/completions/neopbx.fish
complete -c neopbx -f -a '(neopbx __complete (commandline -opc)[2..-1] (commandline -ct) 2>/dev/null)'
`,
}

// runComplete prints the candidates for the last of the words.
func runComplete(t *Table, words []string, env *Env) int {
	for _, c := range completions(t, words) {
		fmt.Fprintln(env.Stdout, c)
	}
	return ExitOK
}

// globalFlagNames are the flags every command takes, as they are
// written: --name, or -n for a short form.
func globalFlagNames() []string {
	var out []string
	for _, names := range []map[string]string{globalValue, globalBool} {
		for name := range names {
			if name == "limit" || name == "offset" || name == "all" {
				continue
			}
			if len(name) == 1 {
				out = append(out, "-"+name)
			} else {
				out = append(out, "--"+name)
			}
		}
	}
	sort.Strings(out)
	return out
}

// completions lists what fits the last word, given the words before it.
func completions(t *Table, words []string) []string {
	if len(words) == 0 {
		words = []string{""}
	}
	current := words[len(words)-1]
	before := words[:len(words)-1]
	var plain []string
	for i := 0; i < len(before); i++ {
		w := before[i]
		if strings.HasPrefix(w, "-") {
			// The value of a flag every command has is no command word
			if name, _, has := splitFlag(w); !has {
				if _, ok := globalValue[name]; ok {
					i++
				}
			}
			continue
		}
		plain = append(plain, w)
	}
	var out []string
	add := func(candidates ...string) {
		for _, c := range candidates {
			if strings.HasPrefix(c, current) {
				out = append(out, c)
			}
		}
	}
	switch {
	case len(plain) == 0:
		if strings.HasPrefix(current, "-") {
			add(globalFlagNames()...)
			break
		}
		add(groupNames(t)...)
		add(metaNames()...)
	case len(plain) == 1:
		switch {
		case t.HasGroup(plain[0]):
			if strings.HasPrefix(current, "-") {
				add("--help")
				break
			}
			for _, c := range t.InGroup(plain[0]) {
				add(c.Action())
			}
		case plain[0] == "completion":
			add("bash", "fish", "zsh")
		case plain[0] == "help":
			add(groupNames(t)...)
			add(metaNames()...)
		case plain[0] == "describe":
			if strings.HasPrefix(current, "-") {
				add("--format")
				break
			}
			add(groupNames(t)...)
		case strings.HasPrefix(current, "-"):
			add(globalFlagNames()...)
		}
	default:
		cmd := t.Find(plain[0], plain[1])
		if cmd == nil {
			if plain[0] == "help" && t.HasGroup(plain[1]) {
				for _, c := range t.InGroup(plain[1]) {
					add(c.Action())
				}
			}
			break
		}
		if strings.HasPrefix(current, "-") {
			for _, f := range cmd.Flags {
				add("--" + f.Name)
				if f.Secret {
					add("--"+f.Name+"-stdin", "--"+f.Name+"-fd")
				}
			}
			if cmd.List {
				add("--limit", "--offset", "--all")
			}
			add(globalFlagNames()...)
		}
		// Values of an enum flag
		if len(before) > 0 {
			last := strings.TrimLeft(before[len(before)-1], "-")
			for _, f := range cmd.Flags {
				if f.Name == last && len(f.Enum) > 0 {
					out = nil
					add(f.Enum...)
				}
			}
		}
	}
	sort.Strings(out)
	return out
}
