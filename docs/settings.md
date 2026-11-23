# Settings

The same editor runs inside System Settings and `kcmshell6 kcm_ambientled`.
**Devices / Presets / Effects / Applications** remain the primary navigation.
At narrow widths KDE collapses the sidebars; child pages stay inside the module.
Changes remain pending until **Apply**; **Reset** reloads saved settings, and
**Defaults** changes pending values for the current section.

## Devices

Add discovered devices individually. Each has an enable switch and automatically joins
Default. Matching application bindings take priority; devices absent from an application
preset keep using Default. Offline/disabled devices
retain their settings; removing a device does not remove its presets. A driver may
expose a keyboard and strips as parts of one physical device/backend.

System LED and USB LampArray backends can appear alongside a specialized driver.
Adding a conflicting alternative leaves it disabled. **Enable this device** becomes
available after the other owner is disabled; the hint names that owner. Apply the
change to switch drivers. Manually enabling conflicting entries in JSON stops both
outputs until the conflict is resolved. Independent devices remain unaffected.

Apply starts or reloads the `klightingd` service. **Enable Ambient screen capture**
controls only the screen source; static assignments, application rules and power
policies keep working when it is disabled. The lightbar checkbox applies the
supported driver's hardware power setting; screen colors are streamed separately.
**Refresh** repeats discovery and reads lightbar settings without applying edits.

The Ambient enable switch is hidden for monochrome devices with fewer than four
nonzero brightness levels (Off is separate). On monochrome devices, **Brightness source**
selects the RGB average or a red/green/blue channel. With only On/Off brightness,
averaging red can round down to Off; use white or select **Red channel** for a red
indicator.

Default cannot be deleted; its layers and device cards can. Removing a device card
requires confirmation and removes its settings from every layer of that preset.
A device absent from Default can still participate in matching application presets.

Device-wide effect pauses and lightbar-off policies are independent, for battery
power and low charge. Pausing Ambient holds its last color; paused notifications
and microphone indicators are transparent. Turning off the lightbar sends black
to all its elements even when effects are paused. The backend stays in control
instead of restoring the factory animation. Returning to AC resumes normal
operation.

Low battery follows KDE's `powerdevilrc` `BatteryManagement/BatteryLowLevel`
(default 10%), with UPower's warning level as fallback if percentage is unavailable.
Low charge while connected to AC does not activate battery rules. A UPower outage
retains the last known policy.

## Presets and selection

A keyboard preset belongs to a driver model. It contains Base, key combinations,
assignments, named groups and local effects. Shared effects are referenced by ID.
Export includes all referenced shared definitions, so the resulting JSON bundle is
portable. Import remaps conflicting IDs and preserves unrelated presets.

Select keys by clicking or dragging; Ctrl adds to a selection. The Group selector
includes driver-provided groups, saved groups and strips. Strip elements also accept
Shift-click ranges. With no selection, or all elements selected, the effect list
edits the default layout. Devices supporting only global color/brightness still
show a full keyboard preview with per-key selection disabled.

**Effects** is an ordered list: use **+** to choose a saved effect or create one
local to the assignment. Reorder with the drag handle or move buttons. Effects
blend from top to bottom with opacity. Shared definitions are marked, and editing
their expanded options changes every assignment using them. Local definitions stay
inside this keyboard preset. Colors have a swatch picker and a hex field.

The lightbar uses the same list and layers as keys. Drivers may supply its shape
and element order; otherwise it appears as a line below the keyboard. Existing
saved gradients remain editable/removable; the Add Gradient entry is intentionally
absent pending a general spatial mapping design.

## Layers and Live Preview

Base is the underlay. Add a layer and record its key combination; replacing the
combination replaces it entirely, and duplicates are rejected. Select its radio
button/name to edit it. At runtime only one matching layer is active: the combination
with the most conditions, with the last row winning ties. Unassigned keys inherit Base.
For example, Ctrl+Shift wins over either Ctrl or Shift regardless of list order.

Generic modifiers accept either physical key; left/right-specific conditions remain
available. A lone generic Shift also follows Caps Lock. Extra modifiers prevent that
fallback, so Shift+Ctrl is not the lone Shift layer. Menu/Copilot key behavior depends
on the input events exposed by the hardware; unsupported Fn Lock cannot be inferred.

**Live Preview** is off by default. It temporarily shows the active combination in
the editor and outlines held keys without changing mouse selection. It watches keys
only while the settings window is active; it is not a separate hardware test mode.

## Effect presets

**Effects** contains individual saved effect presets, not a list of available types.
Effects have independent battery/low-charge pause settings. An optional trigger controls when
a non-Ambient effect runs; see [Effect triggers](#effect-triggers).

**Brightness** scales the result of earlier effects without changing its hue:
100% leaves it unchanged; 0% turns it off. Place it after Solid Color or Ambient.
It supports shared/local presets and assignment intensity, requires no screen
capture, and stays applied while Ambient is paused. Hardware brightness still
limits output; brightness-only devices use their available discrete levels.

![Ambient effect settings with brightness, smoothing and power-saving controls](screenshots/effects.png)

- **Ambient:** screen sampling 1–20 FPS (default 3), LED transitions 1–60 FPS
  (default 60), smoothing 0–3000 ms (default 400), minimum/maximum brightness
  (default 25/70%), and adjustable color temperature. A dominant-color histogram
  works on a 32×18 sample; it does not average every screen pixel. A dark screen
  retains the configured minimum, while hardware brightness Off remains Off.
- **Solid Color:** a constant RGB color, composited with the assignment's opacity.
- **Pulse:** color, smooth-pulse/blink/double-blink pattern and cycle duration.
  An event trigger limits its total duration; a state trigger keeps it running while matched.

**Show above all layers** places non-Ambient assignments in the final composition group,
after the active layer. Assignments within that group blend in list order; a later assignment
can cover an earlier one.

Notifications use KDE's notification watcher API over D-Bus. Screen capture is
needed only for unpaused, assigned Ambient effects. If none needs it, readback
resources are released; static colors do not require a continuous animation timer.

## Applications and files

Add an application binding, enter its exact window class, and select a saved keyboard
preset. **Select Active Window** uses KWin's window picker. Matching is case-insensitive;
for Wayland applications the class normally comes from the application ID. The first
matching enabled rule for the device's model wins; otherwise its default applies.
Search fields filter applications, presets and effects without changing selection IDs.

![Application binding assigning the Code Editor preset to Kate](screenshots/applications.png)

Files live under `$XDG_CONFIG_HOME/kwin-effect-ambient-led/` (normally
`~/.config/kwin-effect-ambient-led/`): `settings-v2.json`, `presets/`, and `effects/`.
These compatibility paths remain unchanged by the project rename. Use Export/Import
for sharing. The index contains local device identities and application bindings;
it is not part of an exported keyboard bundle and should not be published as source.

## Effect triggers

Choose an optional trigger followed by a visual effect: Solid Color, Brightness or Pulse.
Ambient does not accept a trigger. Shared effects and local assignments use the same editor.
Microphone and Notifications are now trigger choices; existing effects migrate automatically.
A pulse repeats while a state condition holds. An event runs the chosen effect for the configured
duration; repeated matching events do not extend it. Unknown/unavailable inputs are inactive.

| Trigger | Observed value |
| --- | --- |
| Microphone | Mute state of the system default input, independently of recording activity |
| Microphone in use | Active PipeWire capture from an audio input; speaker-monitor capture is excluded |
| Camera in use | Active PipeWire camera capture, or an open camera in an observable application of the current user (optional V4L2 backend) |
| Screen capture | Active PipeWire capture from a KWin screen/window stream or a source marked with the Screen role |
| Volume / Sound muted | Default output volume in percent / output mute state, via PulseAudio or PipeWire-Pulse |
| Audio playing | At least one uncorked playback stream; this does not measure audible samples |
| Power profile | `performance`, `balanced` or `power-saver` from power-profiles-daemon |
| Second display | More than one connected DRM connector; a disabled but connected display counts |
| Bluetooth | Any BlueZ adapter is powered |
| Network | NetworkManager's aggregate connection state |
| Touchpad | Any KWin touchpad is enabled |
| Airplane mode | All available WLAN/Bluetooth/WWAN/WiMAX radios are blocked, in hardware or software |
| Keyboard brightness | Highest brightness percentage among exported Linux keyboard-backlight LEDs |
| Notification | Structured application, urgency, category and KDE event-ID filters; notification text is not inspected |
| Power connected | Transition to external power |
| D-Bus | A property or a signal's first argument; a signal with no arguments has value `true` |

With the optional PipeWire observer, the three capture-activity triggers stay active
while a source and its consumer are running with an active link, including calls, previews
and recording. The last active consumer stopping clears the condition. Microphone activity
is independent of mute or sample volume; virtual audio inputs also count. Camera sources are
identified by the Camera role or V4L2/libcamera metadata; unidentified video sources are not
assumed to be cameras or screens. A one-shot screenshot is not a sustained screen-capture
stream. klighting observes metadata only and never requests camera or screen access or
receives media buffers for these triggers. Ambient's native KWin sampling does not create
a PipeWire capture stream and does not activate the screen-capture trigger.

The optional V4L2 observer also detects cameras held open directly, for example by browsers
that bypass PipeWire. It discovers video-capture devices through udev and checks readable
process descriptors of the current user once per second, in a background worker. It handles
already-open cameras and hotplug without a device/model list. Holding a camera open counts
as use even before video streaming starts or while capture is paused. Other users' processes
and processes hidden by permissions are outside this observer's scope. It does not open
video devices, read frames, or request elevated privileges. It runs only for camera triggers.

Both backends are independently optional (`KLIGHTING_PIPEWIRE` and `KLIGHTING_V4L2`). Camera
use is true when either enabled backend confirms it and false when all enabled backends
report absence; otherwise it is unknown. With neither available, camera state is unknown.
Microphone-use and screen-capture detection still require PipeWire; direct ALSA capture and
other capture paths outside its visible graph are not detected. Unknown state activates
neither Yes nor No. PipeWire reconnects automatically, and observers stop when no active
effect needs them.

D-Bus uses separate bus, service, object-path, interface and member fields. It only observes:
there are no commands, method invocation fields, property writes or service activation.
Values are compared by type (boolean, number or text). An absent service, unavailable device,
invalid property or incomplete address leaves the effect inactive. Optional providers need
not be installed. D-Bus properties recover after service-owner changes; the filesystem,
Bluetooth and touchpad observations refresh once per second while needed.

Unassigned elements in a non-default preset inherit the same device's standard Base state
from Default. Assigning one element replaces only that element; the rest keep inheriting.
Own layers apply on top; Default's layers do not. Above-layer effects from Default are part
of its inherited Base state and do not override the application's own assignments or layers.
Empty Base effect lists for keys or strips also inherit Default, including after the last
effect is removed. An empty default assignment leaves other elements inherited; assign
black Solid Color to keep an element or the entire preset intentionally dark.
