import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

/*
  Power + Eco — EcoService.qml
  Background AC/battery detection service.
  Checks for missed AC transitions every five seconds;
  reacts immediately to UPower's onBatteryChanged signal.
*/

Item {
  id: root

  property var shell: null

  // Debounce rapid AC plug/unplug events (e.g. connector bounce)
  property bool pendingPoll: false

  function runPoll() {
    if (!pollProc.running) {
      pollProc.running = true
    } else {
      root.pendingPoll = true
    }
  }

  Process {
    id: pollProc
    command: [decodeURIComponent(String(Qt.resolvedUrl("bin/eco-ctl")).replace(/^file:\/\//, "")), "poll"]
    onExited: {
      if (root.pendingPoll) {
        root.pendingPoll = false
        Qt.callLater(root.runPoll)
      }
    }
  }

  // UPower handles plug/unplug immediately; this is only a fallback check.
  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.runPoll()
  }

  // Immediate reaction to AC plug/unplug via UPower signal — no polling delay
  Connections {
    target: UPower
    function onOnBatteryChanged() {
      // Small delay to let the kernel settle /sys/class/power_supply values
      acDebounce.restart()
    }
  }

  Timer {
    id: acDebounce
    interval: 1200
    repeat: false
    onTriggered: root.runPoll()
  }
}
