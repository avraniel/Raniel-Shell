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
print('Plasma event fixtures passed')
