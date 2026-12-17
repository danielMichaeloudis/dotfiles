import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

Item {
    required property var toplevel
    property int iconSize: 24
    property string iconName: ""
    property int lookupAttempt: 0
    property bool resolvedDesktopEntry: false
    property bool awaitingAppId: true

    width: iconSize
    height: iconSize
    implicitWidth: iconSize
    implicitHeight: iconSize

    property string appId:
        toplevel.appId ||
        toplevel.initialClass ||
        (
            toplevel.lastIpcObject
                ? (
                    toplevel.lastIpcObject.class ||
                    toplevel.lastIpcObject.initialClass ||
                    ""
                  )
                : ""
        )

    function candidates() {
        const result = []

        const add = value => {
            if (
                value &&
                !result.includes(value)
            ) {
                result.push(value)
            }
        }

        add(appId)

        if (toplevel.title) {
            add(toplevel.title)

            const parts = toplevel.title
                .split(/\s+(?:—|–|-|\|)\s+/)
                .map(part => part.trim())

            parts.forEach(add)
        }

        return result
    }

    function resolveDesktopEntry() {
        if (typeof DesktopEntries === "undefined")
            return false

        const names = candidates()

        for (let i = 0; i < names.length; i++) {
            try {
                const entry =
                    DesktopEntries.heuristicLookup(names[i]) ||
                    DesktopEntries.byId(names[i])

                if (entry && entry.icon) {
                    iconName = entry.icon
                    resolvedDesktopEntry = true
                    lookupAttempt = 0
                    awaitingAppId = false

                    console.info(
                        "[WindowIcon]",
                        names[i],
                        "=> desktop entry icon",
                        entry.icon
                    )

                    return true
                }
            } catch (error) {
                console.warn(
                    "[WindowIcon] Desktop entry lookup failed:",
                    names[i],
                    error
                )
            }
        }

        return false
    }

    function resolveIcon() {
        lookupAttempt++

        if (resolvedDesktopEntry)
            return

        if (resolveDesktopEntry())
            return

        if (appId) {
            awaitingAppId = false

            // Use the app ID only after desktop entries are exhausted.
            iconName = appId

            console.info(
                "[WindowIcon]",
                appId,
                "=> app-ID fallback"
            )
        } else if (lookupAttempt < 50) {
            awaitingAppId = true
        }
    }

    Timer {
        id: resolveTimer
        interval: 250
        repeat: true
        running: true
        onTriggered: {
            if (!resolvedDesktopEntry)
                resolveIcon()
            else
                running = false
        }
    }

    Component.onCompleted: resolveIcon()

    IconImage {
        id: icon
        anchors.fill: parent
        asynchronous: false
        source:
            iconName
                ? Quickshell.iconPath(
                    iconName,
                    "application-x-executable"
                  )
                : ""

        onStatusChanged: {
            console.info(
                "[WindowIcon]",
                appId,
                "=>",
                iconName,
                "status:",
                status,
                "size:",
                width + "x" + height
            )

            if (
                status === Image.Error &&
                !resolvedDesktopEntry &&
                lookupAttempt < 50
            ) {
                resolveTimer.restart()
            }
        }
    }
}