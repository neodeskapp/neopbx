package main

import (
	"bufio"
	"context"
	"crypto/rand"
	"encoding/hex"
	"fmt"
	"net"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
	"syscall"
	"time"
)

// The VM image in QEMU on this runner: updated in the console, from an
// uploaded file, or while a call is up, and back; and what Enter shows on its
// screen. -no-reboot ends QEMU when the VM restarts, so a VM that runs on was
// not restarted.

const (
	vmIP    = "192.168.100.10" // the tap network of proof/vm.sh
	vmPhone = "192.168.100.1"
)

type vm struct {
	cmd    *exec.Cmd
	dir    string
	serial string
	gone   chan struct{}
}

func (r *rig) vmProof(ctx context.Context, how, from, to, disk string) {
	r.m.ip, r.m.phoneIP, r.m.work = vmIP, vmPhone, filepath.Dir(disk)
	v := &vm{dir: filepath.Dir(disk), gone: make(chan struct{})}
	r.vmRun = v
	step("the VM image of %s starts", from)
	v.start(ctx, disk)
	b := make([]byte, 12)
	_, _ = rand.Read(b)
	pw := hex.EncodeToString(b)
	hide(pw)
	r.api = newAPI("https://"+vmIP, pw)
	r.waitUp(ctx, from)
	code := ""
	poll(ctx, 2*time.Minute, func() string { return "the serial port shows no setup code" }, func() bool {
		if m := regexp.MustCompile(`Setup code for the first owner: ([A-Z0-9-]+)`).FindAllStringSubmatch(v.log(), -1); m != nil {
			code = m[len(m)-1][1]
		}
		return code != ""
	})
	r.api.do(ctx, "POST", "/api/setup", obj{"username": "owner", "password": pw, "setup_code": code})
	r.setUp(ctx, false)
	r.callInside(ctx)
	boots := v.boots()
	if how == "console" {
		// The menu of the version before is not drawn; it stays open below
		v.key(ctx, "ret")
		pause(ctx, 3*time.Second)
		say("  %s after Enter: the menu shows: %t", from, strings.Contains(r.read(ctx, "before-enter"), "Switch SSH off"))
	}

	if how == "call-up" {
		r.vmCallUp(ctx, to)
		r.vmScreen(ctx, to, "call-up")
		v.same(boots)
		return
	}
	step("update %s to %s (%s)", from, to, how)
	r.vmUpdate(ctx, how, to)
	r.vmCheck(ctx, to)
	r.vmScreen(ctx, to, "after-update")
	v.same(boots)

	step("Go back to %s", from)
	r.api.stepUp(ctx)
	r.api.do(ctx, "POST", "/api/system/updates/go-back", obj{})
	r.waitUp(ctx, from)
	r.api.signIn(ctx)
	r.vmResult(ctx, "went_back")
	r.vmCheck(ctx, from)
	if how == "upload" {
		r.looks(ctx, from, to)
	}

	step("forward again to %s", to)
	r.vmUpdate(ctx, how, to)
	r.vmCheck(ctx, to)
	r.vmScreen(ctx, to, "forward")
	v.same(boots)
}

func (r *rig) vmUpdate(ctx context.Context, how, to string) {
	if how == "console" {
		r.askConsole(ctx, to)
	} else {
		data, err := os.ReadFile(filepath.Join(r.m.work, "bundle.tar"))
		must(err)
		r.api.stepUp(ctx)
		code, answer, err := r.api.raw(ctx, "POST", "/api/system/updates/upload", "application/x-tar", data)
		must(err)
		if code != http.StatusAccepted {
			fail("the upload of the bundle answered %d: %.300s", code, answer)
		}
	}
	start := time.Now()
	r.waitUp(ctx, to)
	r.api.signIn(ctx)
	last := r.vmResult(ctx, "installed")
	pass("%s runs, the update took %.0f s: %v", to, time.Since(start).Seconds(), last)
}

// vmResult waits for the root unit's result.
func (r *rig) vmResult(ctx context.Context, outcome string) obj {
	var last obj
	poll(ctx, 5*time.Minute, func() string { return fmt.Sprintf("FINDING: the update service says %v, not %s", last, outcome) }, func() bool {
		out, err := r.api.try(ctx, "GET", "/api/system/updates", nil)
		if m, ok := out.(obj); err == nil && ok {
			last, _ = m["last_result"].(obj)
		}
		return str(last, "outcome") == outcome
	})
	return last
}

func (r *rig) vmCheck(ctx context.Context, version string) {
	proving := version == r.proving
	if last := r.vmResult(ctx, map[bool]string{true: "installed", false: "went_back"}[proving]); proving && str(last, "reason") != "" {
		fail("FINDING: the update left a step undone: %v", last)
	}
	r.waitUp(ctx, version)
	if have, want := str(r.api.get(ctx, "/api/pbx/status"), "asterisk", "build", "recipe"), r.m.recipe(ctx, version); have != want {
		fail("FINDING: Asterisk is the build %s, not %s", have, want)
	}
	r.ringsAtOnce(ctx, proving)
	r.callInside(ctx)
	kinds := r.home(ctx, "vm-"+version)
	delete(kinds, "appliance_backup_on_vm_only") // right here: there is no backup target
	r.quiet(kinds, proving)
}

// vmCallUp updates while 201 and 202 talk.
func (r *rig) vmCallUp(ctx context.Context, to string) {
	recipe := func() string { return str(r.api.get(ctx, "/api/pbx/status"), "asterisk", "build", "recipe") }
	step("update to %s from an uploaded file while a call is up", to)
	out, err := r.alice.Dial(ctx, "202")
	must(err)
	in, err := r.bob.WaitCall(ctx)
	must(err)
	must(in.Answer(ctx))
	hears := func(when string) {
		c, cancel := context.WithTimeout(ctx, 20*time.Second)
		defer cancel()
		if err := out.HearsOnly(c, bobTone); err != nil {
			fail("FINDING: %s 201 does not hear 202: %v", when, err)
		}
		if err := in.HearsOnly(c, aliceTone); err != nil {
			fail("FINDING: %s 202 does not hear 201: %v", when, err)
		}
	}
	hears("before the update")
	old := recipe()
	r.vmUpdate(ctx, "upload", to)
	hears("after the update")
	if now := recipe(); now != old {
		fail("FINDING: Asterisk went from %s to %s with a call up", old, now)
	}
	say("  the Updates page says: %v; Admin Home: %v", r.vmResult(ctx, "installed"), r.home(ctx, "vm-call-up"))
	must(in.Hangup(ctx))
	must(out.WaitEnded(ctx))
	pass("the call stays up over the update with sound both ways, Asterisk stays %s", old)
	r.callInside(ctx)
}

// vmScreen presses Enter on the VM's screen and reads what it draws.
func (r *rig) vmScreen(ctx context.Context, version, name string) {
	step("Enter on the VM's screen of %s, without a restart of the VM", version)
	v := r.vmRun
	pause(ctx, 3*time.Second)
	if text := r.read(ctx, name+"-screen"); !strings.Contains(text, "NeoPBX "+version) {
		say("NOTE the screen does not read as one that names %s:\n%s", version, text)
	}
	v.key(ctx, "ret")
	pause(ctx, 3*time.Second)
	text := r.read(ctx, name+"-menu")
	for _, w := range []string{"Switch SSH off", "Shut down"} {
		if !strings.Contains(text, w) {
			fail("FINDING: after Enter the screen does not show %q:\n%s", w, text)
		}
	}
	pass("Enter shows the menu")
	v.key(ctx, "down")
	v.key(ctx, "ret")
	pause(ctx, 3*time.Second)
	if text = r.read(ctx, name+"-question"); !strings.Contains(text, "such as") {
		fail("FINDING: the time zone's question does not show:\n%s", text)
	}
	pass("a question with a field shows")
	v.key(ctx, "esc")
	pause(ctx, 2*time.Second)
}

// read takes a picture of the VM's screen and reads its text.
func (r *rig) read(ctx context.Context, name string) string {
	ppm := filepath.Join(r.vmRun.dir, name+".ppm")
	r.vmRun.monitor(ctx, "screendump "+ppm)
	pause(ctx, time.Second)
	png := filepath.Join(r.m.shots, "vm-"+name+".png")
	must(os.MkdirAll(r.m.shots, 0o755))
	local(ctx, "convert", ppm, png)
	big := filepath.Join(r.vmRun.dir, name+"-big.png")
	local(ctx, "convert", ppm, "-colorspace", "Gray", "-negate", "-filter", "Triangle", "-resize", "300%", big)
	out, err := exec.CommandContext(ctx, "tesseract", big, "stdout", "--psm", "6").Output()
	must(err)
	text := string(out)
	// The setup code is used up, but no picture's text has to show it
	return regexp.MustCompile(`[A-Z0-9]{4}-[A-Z0-9]{4}`).ReplaceAllString(text, "****-****")
}

func (v *vm) start(ctx context.Context, disk string) {
	v.serial = filepath.Join(v.dir, "serial.log")
	v.cmd = exec.Command("qemu-system-x86_64", "-machine", "q35", "-accel", "kvm", "-cpu", "host", "-smp", "2", "-m", "3072", "-display", "none", "-vga", "std",
		"-no-reboot", "-serial", "file:"+v.serial, "-monitor", "unix:"+v.dir+"/monitor,server=on,wait=off",
		"-drive", "file="+disk+",if=virtio,format=qcow2", "-nic", "user,model=virtio-net-pci",
		"-nic", "tap,ifname=neopbxtap0,script=no,downscript=no,model=virtio-net-pci")
	v.cmd.Stdout, v.cmd.Stderr = os.Stdout, os.Stderr
	v.cmd.SysProcAttr = &syscall.SysProcAttr{Pdeathsig: syscall.SIGKILL}
	must(v.cmd.Start())
	go func() { _ = v.cmd.Wait(); close(v.gone) }()
}

func (v *vm) log() string {
	b, _ := os.ReadFile(v.serial)
	return strings.ReplaceAll(string(b), "\r", "")
}

func (v *vm) boots() int { return strings.Count(v.log(), "Linux version") }

func (v *vm) same(boots int) {
	select {
	case <-v.gone:
		fail("FINDING: the VM restarted or stopped")
	default:
	}
	if n := v.boots(); n != boots {
		fail("FINDING: the VM started %d times", n)
	}
	pass("the VM was not restarted")
}

func (v *vm) key(ctx context.Context, name string) {
	v.monitor(ctx, "sendkey "+name)
	pause(ctx, 500*time.Millisecond)
}

func (v *vm) monitor(ctx context.Context, command string) {
	c, err := net.Dial("unix", v.dir+"/monitor")
	must(err)
	defer c.Close()
	_ = c.SetDeadline(time.Now().Add(10 * time.Second))
	in := bufio.NewReader(c)
	_, err = in.ReadString(')') // the banner's prompt
	must(err)
	_, err = c.Write([]byte(command + "\n"))
	must(err)
	pause(ctx, 300*time.Millisecond)
}
