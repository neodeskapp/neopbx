#!/usr/bin/python3
"""The released desktop app updates itself on Linux: desktop_linux.py KIND FROM TO

Runs in a session of its own (xvfb-run, dbus-run-session). The app finds and
downloads the update by itself; Quit in the tray, pressed over D-Bus as a
panel does, installs it (AppImage). A deb is only said, and apt installs it.
"""
import glob, hashlib, json, os, subprocess, sys, tempfile, threading, time, urllib.request

import dbus, dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

kind, old, new = sys.argv[1:4]
home = tempfile.mkdtemp()
logs = f'{home}/state/neopbx/logs'
env = dict(os.environ, HOME=home, XDG_STATE_HOME=f'{home}/state', XDG_CONFIG_HOME=f'{home}/config', XDG_DATA_HOME=f'{home}/data')


def say(text): print(text, flush=True)


def fail(text):
    say(f'FAIL {text}')
    say('--- the app\'s log\n' + '\n'.join(lines()[-40:]))
    say('--- processes\n' + '\n'.join(l for l in subprocess.run(['ps', '-eo', 'pid,ppid,stat,args'], capture_output=True, text=True).stdout.splitlines() if 'eopbx' in l or 'NeoPBX' in l))
    if os.path.exists(f'{home}/out.log'): say('--- its output\n' + open(f'{home}/out.log', errors='replace').read()[-3000:])
    os._exit(1)


def manifest(version):
    base = f'https://github.com/neo-stk/neopbx/releases/download/desktop-v{version}'
    files = json.load(urllib.request.urlopen(f'{base}/manifest.json', timeout=60))['files']
    end = {'appimage': '.AppImage', 'deb': '.deb'}[kind]
    f = next(x for x in files if x['name'].endswith(end))
    return base + '/' + f['name'], f['size_bytes'], f['sha256']


def sha(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        while b := f.read(1 << 20): h.update(b)
    return h.hexdigest()


def get(version, to):
    url, size, want = manifest(version)
    urllib.request.urlretrieve(url, to)
    if sha(to) != want: fail(f'{url} is not what the manifest says')
    return size, want


def lines():
    out = []
    for f in sorted(glob.glob(f'{logs}/*')):
        if os.path.isfile(f): out += open(f, errors='replace').read().splitlines()
    return out


def logged(*words): return [l for l in lines() if all(w in l for w in words)]


def wait(what, seconds, done, every=1):
    end = time.time() + seconds
    while time.time() < end:
        if r := done(): return r
        time.sleep(every)
    fail(f'{what} (waited {seconds} s)')


class Watcher(dbus.service.Object):
    """The panel's side of the tray: it notes who registers."""
    items = []

    @dbus.service.method('org.kde.StatusNotifierWatcher', in_signature='s', sender_keyword='sender')
    def RegisterStatusNotifierItem(self, name, sender=None): Watcher.items.append((str(sender), str(name)))

    @dbus.service.method('org.kde.StatusNotifierWatcher', in_signature='s')
    def RegisterStatusNotifierHost(self, name): pass

    @dbus.service.method(dbus.PROPERTIES_IFACE, in_signature='ss', out_signature='v')
    def Get(self, interface, name): return self.GetAll(interface)[name]

    @dbus.service.method(dbus.PROPERTIES_IFACE, in_signature='s', out_signature='a{sv}')
    def GetAll(self, interface):
        return {'IsStatusNotifierHostRegistered': True, 'ProtocolVersion': dbus.Int32(0),
                'RegisteredStatusNotifierItems': dbus.Array([i[1] for i in Watcher.items], signature='s')}


DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
name = dbus.service.BusName('org.kde.StatusNotifierWatcher', bus)
Watcher(bus, '/StatusNotifierWatcher')
threading.Thread(target=GLib.MainLoop().run, daemon=True).start()


def quit_in_tray():
    sender, _ = Watcher.items[-1]
    # A connection of its own: the watcher's belongs to the main loop's thread
    own = dbus.bus.BusConnection(os.environ['DBUS_SESSION_BUS_ADDRESS'])
    item = own.get_object(sender, '/StatusNotifierItem', introspect=False)
    menu = item.Get('org.kde.StatusNotifierItem', 'Menu', dbus_interface=dbus.PROPERTIES_IFACE)
    m = dbus.Interface(own.get_object(sender, menu, introspect=False), 'com.canonical.dbusmenu')
    _, (_, _, rows) = m.GetLayout(dbus.Int32(0), dbus.Int32(-1), dbus.Array([], signature='s'), signature='iias')
    labels = {str(r[1].get('label', '')): int(r[0]) for r in rows}
    if 'Quit' not in labels: fail(f'the tray has no Quit: {labels}')
    m.Event(dbus.Int32(labels['Quit']), 'clicked', dbus.Int32(0, variant_level=1), dbus.UInt32(0), signature='isvu')


def start(program, version):
    before = len(logged('"event":"start"', f'"version":"{version}"'))
    out = open(f'{home}/out.log', 'ab')
    # Detached, as from a menu: the system collects it once it has ended
    subprocess.run(['/bin/sh', '-c', '"$0" &', program], env=env, stdout=out, stderr=out, start_new_session=True)
    wait(f'{program} does not start as {version}', 90, lambda: len(logged('"event":"start"', f'"version":"{version}"')) > before)
    wait('no tray icon', 60, lambda: Watcher.items)


def running(path=''):
    return subprocess.run(['pgrep', '-f', path or '/neopbx$'], capture_output=True, text=True).stdout.split()


for d in ('state', 'config', 'data', 'apps'): os.makedirs(f'{home}/{d}')
began = time.time()
if kind == 'appimage':
    app = f'{home}/apps/NeoPBX.AppImage'
    get(old, app)
    os.chmod(app, 0o755)
    start(app, old)
    say(f'ok   the AppImage {old} runs with an icon in the tray')
    _, size, want = manifest(new)

    def downloaded():
        if bad := logged('"check_failed"'): fail(f'the app\'s look for updates failed: {bad[-1]}')
        return [f for f in glob.glob(f'{tempfile.gettempdir()}/neopbx-update-*/*.AppImage') if os.path.getsize(f) == size]
    f = wait('the app downloaded no update', 40 * 60, downloaded, 5)[0]
    time.sleep(10)
    if sha(f) != want: fail('the download is not the release\'s package')
    say(f'ok   the app found and downloaded {new} by itself after {(time.time() - began) / 60:.0f} min')
    if sha(app) == want: fail('it was installed before Quit')
    quit_in_tray()
    wait(f'{new} did not start after Quit', 120, lambda: logged('"event":"start"', f'"version":"{new}"'))
    if not logged('"installing"', new): fail('the log names no install')
    if sha(app) != want or not os.access(app, os.X_OK): fail('the AppImage is not the new one')
    say(f'ok   Quit in the tray installed {new}, and the app came back as {new}')
    time.sleep(10)
    quit_in_tray()
    wait('the new app does not quit', 60, lambda: not running('/usr/neopbx') and not running('NeoPBX.AppImage'))
    if sha(app) != want: fail('the AppImage changed again')
    start(app, new)
    say(f'ok   it quits and starts again as {new}')
    quit_in_tray()
else:
    deb = [f'{home}/{v}.deb' for v in (old, new)]
    os.chmod(home, 0o755)
    for v, f in zip((old, new), deb): get(v, f)
    apt = ['sudo', 'apt-get', 'install', '-y', '-q', '--no-install-recommends']
    subprocess.run(apt + [deb[0]], check=True, stdout=subprocess.DEVNULL)
    start('/usr/bin/neopbx', old)
    say(f'ok   the deb {old} runs')

    def said():
        if bad := logged('"check_failed"'): fail(f'the app\'s look for updates failed: {bad[-1]}')
        return logged('"by_administrator"', new)
    wait('the app did not say that an update is out', 40 * 60, said, 5)
    if glob.glob(f'{tempfile.gettempdir()}/neopbx-update-*'): fail('it downloaded a package it cannot install')
    say(f'ok   after {(time.time() - began) / 60:.0f} min the app says that {new} is out and an administrator installs it')
    subprocess.run(apt + [deb[1]], check=True, stdout=subprocess.DEVNULL)
    quit_in_tray()
    wait('the old app does not quit', 60, lambda: not running('^/opt/neopbx/neopbx'))
    start('/usr/bin/neopbx', new)
    say(f'ok   apt put {new} over it while it ran, and the app starts as {new}')
    quit_in_tray()
    wait('the new app does not quit', 60, lambda: not running('^/opt/neopbx/neopbx'))
say('=== proven')
os._exit(0)
