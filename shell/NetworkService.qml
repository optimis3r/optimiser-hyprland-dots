import Quickshell
import Quickshell.Io

Scope {
    id: service

    readonly property string helper: Quickshell.env("VESPER_ROOT") + "/bin/network"
    property bool observing: false
    property var state: null
    property string activity: ""
    property string error: ""
    readonly property bool busy: change.running
    property var request: null

    function run(action, label) {
        if (busy)
            return;
        error = "";
        activity = label;
        request = action;
        change.running = true;
    }

    Process {
        command: [service.helper, "panel"]
        running: service.observing
        stdout: SplitParser {
            onRead: line => service.state = JSON.parse(line)
        }
        onExited: if (service.observing)
            service.state = ({available: false})
    }

    Process {
        id: change
        command: [service.helper, "action"]
        stdinEnabled: true
        onStarted: {
            write(JSON.stringify(service.request) + "\n");
            service.request = null;
        }
        stdout: StdioCollector { id: result }
        onExited: {
            try {
                service.error = JSON.parse(result.text).error ?? "";
            } catch (_) {
                service.error = "NetworkManager could not complete the request.";
            }
            service.request = null;
            service.activity = "";
        }
    }
}
