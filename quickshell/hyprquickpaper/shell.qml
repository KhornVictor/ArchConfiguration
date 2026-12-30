import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Effects
import Qt.labs.folderlistmodel
import Quickshell.Wayland

PanelWindow {
    id: main
    readonly property real ui: Screen.height / 1080
    readonly property real refWidth: 1920
    readonly property real refHeight: 500
    property int speed: 6000
    property int animDuration: 280
    property real zoomScale: 0.8
    property real edgeScale: 0.4
    property real hoverScale: configs.hover_scale !== undefined ? configs.hover_scale : 1.08
    property real skewFactor: 0
    property real baseSpacing: 0
    property real edgeSpacing: 80
    property int startPosition: 4
    property bool shadowEnabled: true
    property color shadowColor: "#000000"
    property real shadowOpacity: 0.5
    property real shadowBlur: 0.8
    property real shadowX: 6
    property real shadowY: 6
    property string wallpaperPath: configs.wallpaper_path ? configs.wallpaper_path.replace("$HOME", Quickshell.env("HOME")) : (Quickshell.env("HOME") + "/Desktop/Photo/Wallpaper/")
    property string cachePath: configs.cache_path ? configs.cache_path.replace("$HOME", Quickshell.env("HOME")) : (Quickshell.env("HOME") + "/.cache/quickshell/thumbs/")

    // Mousepad / Touchpad Wheel and Scroll Handler
    property real wheelAccumulator: 0
    property real wheelThreshold: 35 * main.ui

    Timer {
        id: wheelResetTimer
        interval: 240
        repeat: false
        onTriggered: {
            main.wheelAccumulator = 0
        }
    }

    function handleWheel(wheel) {
        wheelResetTimer.restart()
        list.userMoved = true

        const px = wheel.pixelDelta ? wheel.pixelDelta.x : 0
        const py = wheel.pixelDelta ? wheel.pixelDelta.y : 0
        const ax = wheel.angleDelta ? wheel.angleDelta.x : 0
        const ay = wheel.angleDelta ? wheel.angleDelta.y : 0

        // 1. Check for high-resolution touchpad pixel delta (touchpad two-finger scroll)
        if (px !== 0 || py !== 0) {
            // Dominant axis: horizontal swipe (px) or vertical swipe (py)
            const domPixel = Math.abs(px) > Math.abs(py) ? px : py
            main.wheelAccumulator += domPixel

            const thresh = Math.max(25, main.wheelThreshold)
            if (main.wheelAccumulator <= -thresh) {
                const steps = Math.min(3, Math.floor(-main.wheelAccumulator / thresh))
                list.moveSelection(steps, 1.2)
                main.wheelAccumulator += steps * thresh
                if (main.wheelAccumulator < -thresh) main.wheelAccumulator = 0
            } else if (main.wheelAccumulator >= thresh) {
                const steps = Math.min(3, Math.floor(main.wheelAccumulator / thresh))
                list.moveSelection(-steps, 1.2)
                main.wheelAccumulator -= steps * thresh
                if (main.wheelAccumulator > thresh) main.wheelAccumulator = 0
            }
        } else {
            // 2. Mouse wheel notch or touchpad reporting angleDelta
            const domAngle = Math.abs(ax) > Math.abs(ay) ? ax : ay
            if (Math.abs(domAngle) >= 120 && (Math.abs(domAngle) % 120 === 0)) {
                // Discrete mouse wheel notch (120 units per notch)
                const notches = Math.round(domAngle / 120)
                list.moveSelection(-notches, 1.0)
            } else if (Math.abs(domAngle) > 0) {
                // Touchpad / smooth scroll reporting fractional angleDelta
                main.wheelAccumulator += domAngle
                const thresh = 60
                if (main.wheelAccumulator <= -thresh) {
                    list.moveSelection(1, 1.2)
                    main.wheelAccumulator = 0
                } else if (main.wheelAccumulator >= thresh) {
                    list.moveSelection(-1, 1.2)
                    main.wheelAccumulator = 0
                }
            }
        }
    }

    property bool showEmpty: false
    readonly property bool looksEmpty: wallpaperPath !== ""
                                       && folderModel.status === FolderListModel.Ready
                                       && folderModel.count === 0

    onLooksEmptyChanged: {
        if (looksEmpty) {
            emptyDelay.restart()
        } else {
            emptyDelay.stop()
            showEmpty = false
        }
    }

    implicitHeight: Screen.height
    implicitWidth: Screen.width
    color: "transparent"
    aboveWindows: true
    exclusionMode: "Ignore"
    exclusiveZone: 1
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Component.onCompleted: Quickshell.execDetached(["bash", Quickshell.shellPath("cache.sh"), Quickshell.shellDir])

    FileView {
        path: Quickshell.shellPath("config.json")
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: configs
            property string wallpaper_path: "$HOME/Desktop/Photo/Wallpaper/"
            property string cache_path: "$HOME/.cache/quickshell/thumbs/"
            property int number_of_pictures: 7
            property string border_color: "#ffffff"
            property real hover_scale: 1.08
        }
    }

    FolderListModel {
        id: folderModel
        folder: "file://" + main.wallpaperPath
        showDirs: false
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif", "*.mp4", "*.mkv", "*.webm", "*.mov"]
        sortField: FolderListModel.Name
    }

    // Fullscreen backdrop area: handles backdrop clicks, drag swipes, and full-screen wheel/touchpad events
    MouseArea {
        id: outsideClickArea
        anchors.fill: parent
        z: 0

        property real pressX: 0
        property real pressY: 0
        property bool isDragging: false

        onPressed: function(mouse) {
            pressX = mouse.x
            pressY = mouse.y
            isDragging = false
        }

        onWheel: function(wheel) {
            main.handleWheel(wheel)
            wheel.accepted = true
        }

        onPositionChanged: function(mouse) {
            if (Math.abs(mouse.x - pressX) > 20 || Math.abs(mouse.y - pressY) > 20) {
                isDragging = true
            }
        }

        onReleased: function(mouse) {
            const dx = mouse.x - pressX
            if (isDragging && Math.abs(dx) > 40) {
                const steps = Math.min(3, Math.max(1, Math.round(Math.abs(dx) / 100)))
                list.moveSelection(dx < 0 ? steps : -steps, 1.2)
            } else if (!isDragging) {
                // Click anywhere on dark background to close
                Qt.quit()
            }
            isDragging = false
        }

        Rectangle {
            anchors.fill: parent
            color: '#7d000000'
        }
    }

    Timer {
        id: emptyDelay
        interval: 1000
        onTriggered: main.showEmpty = main.looksEmpty
    }

    Column {
        id: emptyState
        anchors.centerIn: parent
        spacing: 10 * main.ui
        z: 2
        visible: main.showEmpty

        Text {
            text: "No wallpapers found"
            color: "#ffffff"
            font.pixelSize: 22 * main.ui
            font.bold: true
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            text: "Add images to:"
            color: "#aaaaaa"
            font.pixelSize: 13 * main.ui
            anchors.horizontalCenter: parent.horizontalCenter
        }

        TextEdit {
            id: pathText
            text: main.wallpaperPath
            color: "#dddddd"
            font.pixelSize: 14 * main.ui
            readOnly: true
            selectByMouse: true
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
        }
    }

    ListView {
        id: list
        width: parent.width
        height: tileHeight
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        z: 1
        focus: true
        interactive: false
        model: folderModel
        orientation: ListView.Horizontal
        spacing: 0
        clip: true
        cacheBuffer: 400 * main.ui
        boundsBehavior: Flickable.StopAtBounds

        property int selectedIndex: main.startPosition

        readonly property real tileHeight: main.refHeight * main.ui
        readonly property real tileWidth: (main.refWidth / Math.max(1, configs.number_of_pictures) - 10) * main.ui

        readonly property real viewportCenterX: width / 2
        readonly property real falloffRadius: (main.refWidth / 2) * main.ui

        readonly property real step: tileWidth + main.baseSpacing * main.ui
        readonly property real sideMargin: Math.max(0, viewportCenterX - tileWidth / 2)
        property bool ready: false
        property bool userMoved: false

        leftMargin: sideMargin
        rightMargin: sideMargin

        function clampIndex(i) { return Math.max(0, Math.min(i, count - 1)) }

        // contentX that puts tile i exactly in the middle of the viewport.
        function centerX(i) {
            const it = itemAtIndex(i)
            if (it) return it.x + tileWidth / 2 - width / 2
            return i * step - sideMargin
        }

        function ensureVisibleAnimated(i) {
            contentX = centerX(i)
        }

        function centerOnStart() {
            if (userMoved || count <= 0 || configs.number_of_pictures <= 0) return
            selectedIndex = clampIndex(main.startPosition)
            contentX = centerX(selectedIndex)
            ready = true
        }

        function activateCurrent() {
            Quickshell.execDetached(["bash", Quickshell.shellPath("commands.sh"), folderModel.get(selectedIndex, "filePath")])
            Qt.quit()
        }

        function selectIndex(i) {
            userMoved = true
            anim.velocity = main.speed
            selectedIndex = clampIndex(i)
            ensureVisibleAnimated(selectedIndex)
        }

        function moveSelection(delta, speedMultiplier) {
            userMoved = true
            anim.velocity = main.speed * (speedMultiplier || 1.0)
            selectedIndex = clampIndex(selectedIndex + delta)
            ensureVisibleAnimated(selectedIndex)
        }

        onCountChanged: centerOnStart()
        onWidthChanged: centerOnStart()
        onTileWidthChanged: centerOnStart()


        Connections {
            target: configs
            function onNumber_of_picturesChanged() { list.centerOnStart() }
        }

        Behavior on contentX {
            enabled: list.ready
            SmoothedAnimation {
                id: anim
                property real velocity: main.speed
                duration: main.animDuration
                reversingMode: SmoothedAnimation.Immediate
            }
        }

        delegate: Item {
            id: delegateItem
            width: list.tileWidth
            height: list.tileHeight
            z: itemMouseArea.containsMouse ? 100 : (delegateItem.active ? 20 : Math.max(1, 10 - Math.min(9, Math.round(delegateItem.distance / 120))))

            property bool active: index === list.selectedIndex
            readonly property bool isGif: fileName.toLowerCase().endsWith(".gif")
            readonly property real baseWidth: list.tileWidth
            readonly property real baseCenterX: x - list.contentX + baseWidth / 2
            readonly property real distance: Math.abs(baseCenterX - list.viewportCenterX)
            readonly property real fraction: Math.min(1, distance / list.falloffRadius)
            readonly property real compression: { const t = fraction; return t * t * t * t }
            readonly property real edgeOffset: {
                const amount = main.edgeSpacing * main.ui * compression
                return baseCenterX < list.viewportCenterX ? amount : -amount
            }
            readonly property real scaleFactor: {
                const t = 1 - fraction * fraction * (3 - 2 * fraction)
                return main.edgeScale + (main.zoomScale - main.edgeScale) * t
            }

            Item {
                id: content
                anchors.verticalCenter: parent.verticalCenter
                width: delegateItem.baseWidth * delegateItem.scaleFactor
                height: delegateItem.height * Math.min(1, delegateItem.scaleFactor)
                x: (delegateItem.baseWidth - width) / 2 + delegateItem.edgeOffset

                scale: (itemMouseArea.containsMouse && !itemMouseArea.isDragging && list.ready) ? main.hoverScale : 1.0

                Behavior on scale {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }

                Image {
                    id: shadowImage
                    x: main.shadowX * main.ui
                    y: main.shadowY * main.ui
                    width: parent.width
                    height: parent.height
                    source: img.source
                    sourceSize.width: img.sourceSize.width
                    sourceSize.height: img.sourceSize.height
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                    smooth: true
                    visible: main.shadowEnabled
                    opacity: main.shadowOpacity
                    layer.enabled: true
                    layer.effect: MultiEffect { brightness: -1; blurEnabled: true; blur: main.shadowBlur }
                    transform: Shear { xFactor: main.skewFactor }
                }

                Text {
                    id: alt
                    text: ""
                    color: configs.border_color
                    anchors.centerIn: parent
                    font.pixelSize: 16 * main.ui
                    transform: Shear { xFactor: main.skewFactor }
                }

                Image {
                    id: img
                    anchors.fill: parent
                    opacity: (itemMouseArea.containsMouse || delegateItem.active) ? 1.0 : 0.93
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: false
                    cache: false
                    smooth: true
                    source: "file://" + main.cachePath + fileName
                    sourceSize.width: delegateItem.baseWidth * main.zoomScale
                    sourceSize.height: delegateItem.height
                    transform: Shear { xFactor: main.skewFactor }

                    Behavior on opacity {
                        NumberAnimation { duration: 150 }
                    }

                    Timer {
                        id: retryTimer
                        interval: 1000
                        repeat: true
                        onTriggered: { const s = img.source; img.source = ""; img.source = s }
                    }

                    onStatusChanged: {
                        if (status === Image.Error) { alt.text = "Caching"; retryTimer.start() }
                    }
                }

                AnimatedImage {                        
                    id: gifImage
                    anchors.fill: parent
                    z: 5
                    source: (delegateItem.isGif && delegateItem.active) ? ("file://" + filePath) : ""
                    visible: status === AnimatedImage.Ready
                    playing: visible
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                    smooth: true
                    opacity: 0.95
                    transform: Shear { xFactor: main.skewFactor }
                }

                Rectangle {
                    z: 10
                    anchors.fill: parent
                    visible: delegateItem.active
                    color: "transparent"
                    border.width: Math.max(1, Math.round(2 * main.ui))
                    border.color: configs.border_color
                    transform: Shear { xFactor: main.skewFactor }
                }

                // Mousepad & Touchpad interactive area for each card
                MouseArea {
                    id: itemMouseArea
                    anchors.fill: parent
                    z: 20
                    hoverEnabled: list.ready
                    cursorShape: Qt.PointingHandCursor

                    property real pressX: 0
                    property real pressY: 0
                    property bool isDragging: false

                    onPressed: function(mouse) {
                        pressX = mouse.x
                        pressY = mouse.y
                        isDragging = false
                    }

                    onPositionChanged: function(mouse) {
                        if (Math.abs(mouse.x - pressX) > 15) {
                            isDragging = true
                        }
                    }

                    onReleased: function(mouse) {
                        const dx = mouse.x - pressX
                        if (isDragging && Math.abs(dx) > 35) {
                            // Drag gesture: swipe left advances, swipe right moves back
                            const steps = Math.min(3, Math.max(1, Math.round(Math.abs(dx) / (list.tileWidth * 0.4))))
                            list.moveSelection(dx < 0 ? steps : -steps, 1.2)
                        } else if (!isDragging) {
                            // Clean tap / click
                            list.userMoved = true
                            if (list.selectedIndex === index) {
                                // Centered card tapped -> activate & apply!
                                list.activateCurrent()
                            } else {
                                // Side card tapped -> smoothly center & focus!
                                list.selectIndex(index)
                            }
                        }
                        isDragging = false
                    }

                    onDoubleClicked: function(mouse) {
                        list.userMoved = true
                        list.selectedIndex = index
                        list.activateCurrent()
                    }

                    onWheel: function(wheel) {
                        main.handleWheel(wheel)
                        wheel.accepted = true
                    }
                }
            }
        }

        Keys.onPressed: function(event) {
            const fast = event.isAutoRepeat ? 2 : 1
            switch (event.key) {
            case Qt.Key_Left:
            case Qt.Key_A:
            case Qt.Key_H:
                userMoved = true
                moveSelection(-1, fast)
                break
            case Qt.Key_Right:
            case Qt.Key_D:
            case Qt.Key_L:
                userMoved = true
                moveSelection(1, fast)
                break
            case Qt.Key_Return:
            case Qt.Key_Enter:
            case Qt.Key_Space:
                if (count > 0) activateCurrent()
                break
            case Qt.Key_W:
            case Qt.Key_Escape:
            case Qt.Key_Q:
                Qt.quit()
                break
            default:
                return
            }
            event.accepted = true
        }
    }
}
