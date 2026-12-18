"""Exercise the notification bridge contract without touching the session bus."""
from pathlib import Path
import sys
sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'modules/frame'))
import plasma_events as events

args = (2, 'Player', 1, '', 'New track', 'private body', [], {}, -1)
assert events.notification(args) == dict(kind='notice', number=2, previous=1, app='Player', title='New track')
assert events.notification((*args[:7], {'transient': True}, -1)) is None
interface = events.Gio.DBusNodeInfo.new_for_xml(events.WATCHER).interfaces[0]
assert ''.join(a.signature for a in interface.methods[0].in_args) == 'ususssasa{sv}i'

class FakeBus:
    def call_sync(self, *args):
        return events.GLib.Variant('(a{sv})', ({
            'count': events.GLib.Variant('u', 2),
            'current': events.GLib.Variant('s', 'b'),
            'desktops': events.GLib.Variant('a(iss)', [(0,'a','First'), (1,'b','Second')])
        },))

bridge = events.Bridge.__new__(events.Bridge)
bridge.bus = FakeBus()
received = []
events.emit = lambda **kwargs: received.append(kwargs)
bridge.desktops()
assert received == [dict(kind='desktop', current=2, count=2)]
class NotificationBus:
    def __init__(self, inhibited):
        self.inhibited = inhibited

    def call_sync(self, *args):
        assert args[3] == 'Get' and args[4].unpack() == (events.SERVICE, 'Inhibited')
        return events.GLib.Variant('(v)', (events.GLib.Variant('b', self.inhibited),))

events.os.environ.pop('RANIEL_AUTO_PREVIEW', None)
bridge.bus = NotificationBus(True)
assert not bridge.can_preview()
bridge.bus = NotificationBus(False)
assert bridge.can_preview()
events.os.environ['RANIEL_AUTO_PREVIEW'] = '0'
assert not bridge.can_preview()
from tempfile import TemporaryDirectory
with TemporaryDirectory() as tmp:
    config = Path(tmp) / 'plasmanotifyrc'
    assert not events.native_popups_disabled({}, config)
    config.write_text('[Notifications]\nPopupsEnabled=false\n[Applications][org.test]\nShowPopups=false\n'
                      '[Applications][@other]\nShowPopups=true\n[Services][sample]\nShowPopups=false\n')
    assert events.native_popups_disabled({'desktop-entry': 'org.test.desktop'}, config)
    assert events.native_popups_disabled({'x-kde-appname': 'sample'}, config)
    assert not events.native_popups_disabled({'desktop-entry': 'other'}, config)
    assert not events.native_popups_disabled({}, config)
    config.write_text('[Applications][@other]\nShowPopups=false\n')
    assert events.native_popups_disabled({}, config)
    config.write_text('broken config')
    assert not events.native_popups_disabled({}, config)
print('Plasma event fixtures passed')
