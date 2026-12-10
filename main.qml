import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Window
import "components"

Rectangle {
    id: root

    width: 1200
    height: 760
    color: assetBackend.themeColor("#0A1020", assetBackend.theme)
    clip: true

    property string activeSection: "Overview"
    property bool authenticated: false
    property bool firstTimeLogin: false
    property string loginMessage: ""
    property bool loginBusy: false
    property bool firstInstallation: false
    property bool bootVisible: false
    property bool setupVisible: false

    // Live SQLite dashboard snapshot. Values remain blank until the
    // backend successfully reads the database; no demo numbers are shown.
    property var dashboardData: ({ success: false })
    property string clockTime: "--:--"
    property string clockDate: "Loading date..."

    function refreshDashboardData() {
        try {
            var result = assetBackend.getDashboardData()
            if (result && result.success) {
                dashboardData = result
            } else {
                dashboardData = result || ({ success: false })
                console.warn(
                    "Dashboard data could not be loaded:",
                    dashboardData.error || "Unknown database error"
                )
            }
        } catch (error) {
            dashboardData = ({ success: false, error: String(error) })
            console.error("Dashboard refresh failed:", error)
        }
    }

    function twoDigits(value) {
        return value < 10 ? "0" + value : String(value)
    }

    function updateClock() {
        var now = new Date()
        var hour = now.getHours()
        var hour12 = hour % 12
        if (hour12 === 0)
            hour12 = 12

        var days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
        var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

        clockTime = twoDigits(hour12) + ":"
                    + twoDigits(now.getMinutes()) + ":"
                    + twoDigits(now.getSeconds())
                    + (hour >= 12 ? " PM" : " AM")

        var dateValue = now.getFullYear() + "-" + twoDigits(now.getMonth() + 1) + "-" + twoDigits(now.getDate())
        clockDate = assetBackend.formatDate(dateValue)
    }

    function dashboardCount(key) {
        if (!dashboardData || dashboardData.success !== true)
            return "—"
        return String(Number(dashboardData[key] || 0))
    }

    function dashboardMoney() {
        if (!dashboardData || dashboardData.success !== true)
            return "—"
        var amount = Number(dashboardData.maintenanceCost || 0)
        return "৳ " + amount.toLocaleString(Qt.locale("en_US"), "f", 2)
    }

    function dashboardPercent(key) {
        if (!dashboardData || dashboardData.success !== true)
            return "—"
        var total = Number(dashboardData.totalAssets || 0)
        if (total <= 0)
            return "0%"
        var value = Number(dashboardData[key] || 0) * 100 / total
        return value.toFixed(1) + "%"
    }

    function conditionRatio(key) {
        if (!dashboardData || dashboardData.success !== true)
            return 0
        var total = Number(dashboardData.totalAssets || 0)
        if (total <= 0)
            return 0
        return Math.max(0, Math.min(1,
            Number(dashboardData[key] || 0) / total
        ))
    }

    function maintenanceStatusColor(status) {
        var value = String(status || "").toLowerCase()
        if (value.indexOf("complete") >= 0 || value.indexOf("closed") >= 0)
            return "#68D9B0"
        if (value.indexOf("progress") >= 0 || value.indexOf("pending") >= 0)
            return "#F2B76F"
        if (value.indexOf("urgent") >= 0 || value.indexOf("cancel") >= 0)
            return "#F18C9B"
        return "#83CFFF"
    }

    Timer {
        id: dashboardClockTimer
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.updateClock()
    }

    Connections {
        target: assetBackend
        function onAssetsChanged() {
            root.refreshDashboardData()
        }
        function onMaintenanceChanged() {
            root.refreshDashboardData()
        }
    }

    Component.onCompleted: {
        updateClock()
        firstInstallation = assetBackend.isFirstInstallation()
        firstTimeLogin = assetBackend.adminLoginNeedsSetup()
        if (firstInstallation) {
            bootVisible = true
            setupVisible = false
        }
    }

    onDashboardDataChanged: {
        // The dashboard is data-driven; its progress bars update through
        // bindings, without a continuously repainting chart canvas.
    }

    // Window state is read from the containing QQuickView.
    readonly property bool isFullScreen: Window.visibility === Window.FullScreen

    function toggleFullScreen() {
        var appWindow = Window.window
        if (!appWindow)
            return

        if (isFullScreen)
            appWindow.showMaximized()
        else
            appWindow.showFullScreen()
    }

    // Open the dedicated repair/service list. When an asset ID is supplied,
    // the detail panel selects that asset immediately.
    function openAttentionAssets(assetId) {
        activeSection = "Needs Attention"
        attentionPage.refreshData(Number(assetId || 0))
    }

    function exitFullScreen() {
        var appWindow = Window.window
        if (appWindow && isFullScreen)
            appWindow.showMaximized()
    }

    // Global keyboard controls. Escape restores the maximized window.
    Shortcut {
        sequence: "F11"
        context: Qt.ApplicationShortcut
        onActivated: root.toggleFullScreen()
    }

    Shortcut {
        sequence: "Escape"
        context: Qt.WindowShortcut
        enabled: root.isFullScreen
        onActivated: root.exitFullScreen()
    }

    Item {
        id: workspace
        anchors.fill: parent
        visible: root.authenticated
        enabled: root.authenticated
        opacity: root.authenticated ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 1050; easing.type: Easing.InOutCubic } }

    AuroraBackground {
        id: backgroundScene
        anchors.fill: parent
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 18

        // SIDEBAR

        GlassPanel {
            id: sidebar

            Layout.preferredWidth: 235
            Layout.minimumWidth: 215
            Layout.fillHeight: true

            backdropSource: backgroundScene
            glassTint: 0.035

            ColumnLayout {
                id: sidebarContent
                anchors.fill: parent
                anchors.margins: 18
                spacing: Math.max(5, Math.min(9, height * 0.012))

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 11

                    Image {
                        id: sidebarUniversityCrest
                        Layout.preferredWidth: 62 * assetBackend.fontScale
                        Layout.preferredHeight: 88 * assetBackend.fontScale
                        source: "assets/images/bubt_crest.png"
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        asynchronous: false
                    }

                    ColumnLayout {
                        // Keep the brand block constrained to the available sidebar width.
                        // Without these width constraints, the long subtitle can force the
                        // RowLayout beyond the sidebar and overlap the page content.
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.maximumWidth: sidebarContent.width - (62 * assetBackend.fontScale) - 11
                        spacing: 3

                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: "BUBTAms"
                            color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                            font.pixelSize: 21 * assetBackend.fontScale
                            font.weight: Font.Bold
                            wrapMode: Text.NoWrap
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: assetBackend.translateText("ASSET MANAGEMENT SYSTEM", assetBackend.language)
                            color: assetBackend.themeColor("#E0E8F5", assetBackend.theme)
                            font.pixelSize: 9 * assetBackend.fontScale
                            font.letterSpacing: 0.55
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                        }

                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: assetBackend.adminName
                            color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                            font.pixelSize: 10.5 * assetBackend.fontScale
                            font.weight: Font.DemiBold
                            Layout.topMargin: 3
                            wrapMode: Text.WordWrap
                            maximumLineCount: 1
                            elide: Text.ElideRight
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.topMargin: 10
                    Layout.bottomMargin: 7
                    height: 1
                    color: assetBackend.themeColor("#36FFFFFF", assetBackend.theme)
                }

                Text {
                    text: assetBackend.translateText("WORKSPACE", assetBackend.language)
                    color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                    font.pixelSize: 11 * assetBackend.fontScale
                    font.weight: Font.Bold
                    font.letterSpacing: 1.4
                    Layout.leftMargin: 7
                }

                Repeater {
                    id: navRepeater
                    model: [
                        "Overview",
                        "Asset Registry",
                        "Locations",
                        "Maintenance",
                        // "Reports",   // hidden for now - will be built later
                        "Settings"
                    ]

                    delegate: Item {
                        id: navItem

                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.max(
                            30,
                            Math.min(49, (sidebarContent.height - 250) / Math.max(1, navRepeater.count))
                        )

                        property bool selected: root.activeSection === modelData
                        property bool hovered: navMouse.containsMouse
                        property bool pressed: navMouse.pressed

                        // Shared glass material for every navigation item.
                        GlassPanel {
                            id: navGlass
                            anchors.fill: parent
                            radius: 14
                            backdropSource: backgroundScene
                            blurAmount: 0.58

                            glassTint: navItem.selected ? 0.15
                                       : navItem.hovered ? 0.115 : 0.075

                            sheen: navItem.selected ? 1.0
                                   : navItem.hovered ? 0.92 : 0.78

                            showEdge: true

                            Behavior on glassTint {
                                NumberAnimation {
                                    duration: 170
                                    easing.type: Easing.OutCubic
                                }
                            }

                            Behavior on sheen {
                                NumberAnimation {
                                    duration: 170
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: 14
                            color: "transparent"
                            border.width: navItem.selected ? 1 : 0
                            border.color: assetBackend.themeColor("#9ADFFFFF", assetBackend.theme)
                        }

                        Rectangle {
                            width: 3
                            height: (25 * assetBackend.fontScale)
                            radius: 2
                            anchors.left: parent.left
                            anchors.leftMargin: 1
                            anchors.verticalCenter: parent.verticalCenter
                            color: assetBackend.themeColor("#B8EDFF", assetBackend.theme)
                            visible: navItem.selected
                        }

                        Image {
                            id: navIcon
                            anchors.left: parent.left
                            anchors.leftMargin: 15
                            anchors.verticalCenter: parent.verticalCenter
                            width: 23 * assetBackend.fontScale
                            height: 23 * assetBackend.fontScale
                            source: {
                                var iconName = "panels-top-left"
                                switch (modelData) {
                                    case "Overview": iconName = "panels-top-left"; break
                                    case "Asset Registry": iconName = "boxes"; break
                                    case "Locations": iconName = "map-pinned"; break
                                    case "Maintenance": iconName = "toolbox"; break
                                    case "Settings": iconName = "settings-2"; break
                                }
                                return "assets/icons/" + iconName +
                                       (navItem.selected ? "-active.svg" : "-inactive.svg")
                            }
                            sourceSize.width: 48
                            sourceSize.height: 48
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                        }

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 48
                            anchors.verticalCenter: parent.verticalCenter
                            text: assetBackend.translateText(modelData, assetBackend.language)
                            color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                            font.pixelSize: 14 * assetBackend.fontScale
                            font.weight: navItem.selected
                                         ? Font.DemiBold : Font.Medium
                        }

                        MouseArea {
                            id: navMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                if (modelData === "Settings")
                                    settingsPage.resetToGeneralSettings()
                                if (modelData === "Locations")
                                    locationsPage.refresh()
                                root.activeSection = modelData
                            }
                        }

                        scale: navItem.pressed ? 0.992
                               : navItem.hovered ? 1.012 : 1.0

                        Behavior on scale {
                            NumberAnimation {
                                duration: 150
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }

                Item {
                    Layout.fillHeight: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: assetBackend.themeColor("#30FFFFFF", assetBackend.theme)
                }

                GlassPanel {
                    Layout.fillWidth: true
                    Layout.preferredHeight: (66 * assetBackend.fontScale)

                    radius: 12
                    backdropSource: backgroundScene
                    glassTint: 0.045

                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: assetBackend.themeColor("#103DCC9C", assetBackend.theme)
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 4

                        RowLayout {
                            spacing: 8

                            Rectangle {
                                width: 8
                                height: 8
                                radius: 4
                                color: assetBackend.themeColor("#57D9A3", assetBackend.theme)
                            }

                            Text {
                                text: assetBackend.translateText("OFFLINE MODE", assetBackend.language)
                                color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                                font.pixelSize: 12 * assetBackend.fontScale
                                font.weight: Font.Bold
                                font.letterSpacing: 0.8
                            }
                        }

                        Text {
                            text: assetBackend.translateText("Local database active", assetBackend.language)
                            color: assetBackend.themeColor("#E0EAEF", assetBackend.theme)
                            font.pixelSize: 12 * assetBackend.fontScale
                        }
                    }
                }

                Text {
                    text: assetBackend.applicationName + "  •  Version 1.0"
                    color: assetBackend.themeColor("#E0E8F5", assetBackend.theme)
                    font.pixelSize: 11 * assetBackend.fontScale
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 5
                }
            }
        }

        // PAGE CONTAINER

        StackLayout {
            id: pageStack

            Layout.fillWidth: true
            Layout.fillHeight: true

            currentIndex:
                root.activeSection === "Asset Registry" ? 1
                : root.activeSection === "Needs Attention" ? 2
                : root.activeSection === "Maintenance" ? 3
                : root.activeSection === "Settings" ? 4
                : root.activeSection === "Locations" ? 5
                : 0

            // OVERVIEW PAGE

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 19

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: (72 * assetBackend.fontScale)

                    ColumnLayout {
                        spacing: 5

                        Text {
                            text: assetBackend.translateText("Overview", assetBackend.language)
                            color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                            font.pixelSize: 29 * assetBackend.fontScale
                            font.weight: Font.Bold
                        }

                        Text {
                            text: assetBackend.translateText("Your campus assets at a glance.", assetBackend.language)
                            color: assetBackend.themeColor("#E0E8F5", assetBackend.theme)
                            font.pixelSize: 14 * assetBackend.fontScale
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        id: dashboardClockCard
                        Layout.preferredWidth: 205
                        Layout.minimumWidth: 195
                        Layout.preferredHeight: (56 * assetBackend.fontScale)
                        Layout.alignment: Qt.AlignVCenter
                        radius: 13
                        color: assetBackend.themeColor("#26FFFFFF", assetBackend.theme)
                        border.width: 1
                        border.color: assetBackend.themeColor("#48FFFFFF", assetBackend.theme)
                        visible: true

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 10
                            anchors.topMargin: 5
                            anchors.bottomMargin: 5
                            spacing: 1

                            Text {
                                text: root.clockTime
                                color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                                font.pixelSize: 19 * assetBackend.fontScale
                                font.weight: Font.DemiBold
                                font.family: "Consolas"
                            }

                            Text {
                                text: root.clockDate
                                color: assetBackend.themeColor("#E1EAF6", assetBackend.theme)
                                font.pixelSize: 10 * assetBackend.fontScale
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Rectangle {
                        id: fullScreenButton
                        Layout.preferredWidth: 43
                        Layout.preferredHeight: (43 * assetBackend.fontScale)
                        radius: 12
                        color: fullScreenMouse.containsMouse
                               ? "#35FFFFFF" : "#18FFFFFF"
                        border.width: 1
                        border.color: assetBackend.themeColor("#55FFFFFF", assetBackend.theme)

                        Text {
                            anchors.centerIn: parent
                            text: root.isFullScreen ? "⧉" : "⛶"
                            color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                            font.pixelSize: 23 * assetBackend.fontScale
                        }

                        MouseArea {
                            id: fullScreenMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.toggleFullScreen()
                        }
                    }
                }

                // LIVE SUMMARY CARDS

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 13

                    Repeater {
                        // Use an integer model so each displayed value remains
                        // a live binding when dashboardData changes.
                        model: 4

                        delegate: GlassPanel {
                            id: summaryCard

                            Layout.fillWidth: true
                            Layout.preferredHeight: (142 * assetBackend.fontScale)

                            property string cardTitle: index === 0 ? "REGISTERED ASSETS"
                                                        : index === 1 ? "IN SERVICE"
                                                        : index === 2 ? "NEEDS ATTENTION"
                                                        : "TOTAL MAINTENANCE COST"
                            property string cardValue: index === 0 ? root.dashboardCount("totalAssets")
                                                        : index === 1 ? root.dashboardCount("inService")
                                                        : index === 2 ? root.dashboardCount("needsAttention")
                                                        : root.dashboardMoney()
                            property string cardNote: index === 0 ? "All registered campus assets"
                                                       : index === 1 ? "Currently operational"
                                                       : index === 2 ? "Maintenance or inspection"
                                                       : Number(root.dashboardData.maintenanceRecordCount || 0) === 0
                                                         ? "No maintenance expenses recorded yet"
                                                         : "Total of " + root.dashboardCount("maintenanceRecordCount") + " maintenance records"
                            property color cardAccent: index === 0 ? "#83CFFF"
                                                       : index === 1 ? "#68D9B0"
                                                       : index === 2 ? "#F2B76F"
                                                       : "#B9A2FF"

                            backdropSource: backgroundScene
                            glassTint: 0.13

                            Rectangle {
                                width: 3
                                height: (48 * assetBackend.fontScale)
                                radius: 2
                                color: summaryCard.cardAccent
                                anchors.left: parent.left
                                anchors.leftMargin: 15
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 27
                                anchors.rightMargin: 12
                                anchors.topMargin: 17
                                anchors.bottomMargin: 14
                                spacing: 7

                                Text {
                                    Layout.fillWidth: true
                                    text: summaryCard.cardTitle
                                    color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                                    font.pixelSize: 11 * assetBackend.fontScale
                                    font.weight: Font.Bold
                                    font.letterSpacing: 0.5
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: summaryCard.cardValue
                                    color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                                    font.pixelSize: index === 3 ? 24 : 30
                                    font.weight: Font.Bold
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: index === 2 ? "Click to view repair / service list" : summaryCard.cardNote
                                    color: assetBackend.themeColor("#E0E8F5", assetBackend.theme)
                                    font.pixelSize: 11 * assetBackend.fontScale
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                z: 20
                                enabled: index === 2 || index === 3
                                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: {
                                    if (index === 2)
                                        root.openAttentionAssets()
                                    else
                                        root.activeSection = "Maintenance"
                                }
                            }
                        }
                    }
                }

                // LOWER DASHBOARD PANELS

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 14

                    GlassPanel {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumWidth: 250

                        backdropSource: backgroundScene
                        glassTint: 0.14

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 19
                            spacing: 12

                            RowLayout {
                                Layout.fillWidth: true

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3

                                    Text {
                                        text: assetBackend.translateText("Asset condition", assetBackend.language)
                                        color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                                        font.pixelSize: 19 * assetBackend.fontScale
                                        font.weight: Font.DemiBold
                                    }

                                    Text {
                                        text: assetBackend.translateText("Live distribution from SQLite", assetBackend.language)
                                        color: assetBackend.themeColor("#E0E8F5", assetBackend.theme)
                                        font.pixelSize: 12 * assetBackend.fontScale
                                    }
                                }

                                Rectangle {
                                    Layout.preferredWidth: 73
                                    Layout.preferredHeight: (27 * assetBackend.fontScale)
                                    radius: 13
                                    color: assetBackend.themeColor("#1F68D9A8", assetBackend.theme)
                                    border.width: 1
                                    border.color: assetBackend.themeColor("#4568D9A8", assetBackend.theme)

                                    Text {
                                        anchors.centerIn: parent
                                        text: assetBackend.translateText("LIVE DATA", assetBackend.language)
                                        color: assetBackend.themeColor("#A5F0D2", assetBackend.theme)
                                        font.pixelSize: 9 * assetBackend.fontScale
                                        font.weight: Font.Bold
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.topMargin: 3
                                spacing: 12

                                ColumnLayout {
                                    spacing: 3

                                    Text {
                                        text: root.dashboardData.success
                                              ? root.dashboardPercent("inService")
                                              : "—"
                                        color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                                        font.pixelSize: 34 * assetBackend.fontScale
                                        font.weight: Font.Bold
                                    }

                                    Text {
                                        text: assetBackend.translateText("Operational rate", assetBackend.language)
                                        color: assetBackend.themeColor("#D7E2F1", assetBackend.theme)
                                        font.pixelSize: 12 * assetBackend.fontScale
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                ColumnLayout {
                                    spacing: 3
                                    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

                                    Text {
                                        text: root.dashboardData.success
                                              ? root.dashboardCount("inService") + " / "
                                                + root.dashboardCount("totalAssets")
                                              : "—"
                                        color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                                        font.pixelSize: 17 * assetBackend.fontScale
                                        font.weight: Font.DemiBold
                                        horizontalAlignment: Text.AlignRight
                                    }

                                    Text {
                                        text: assetBackend.translateText("In service", assetBackend.language)
                                        color: assetBackend.themeColor("#D7E2F1", assetBackend.theme)
                                        font.pixelSize: 11 * assetBackend.fontScale
                                        horizontalAlignment: Text.AlignRight
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: assetBackend.themeColor("#45FFFFFF", assetBackend.theme)
                            }

                            // GOOD CONDITION
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { text: assetBackend.translateText("Good", assetBackend.language); color: assetBackend.themeColor("#FFFFFF", assetBackend.theme); font.pixelSize: 12 * assetBackend.fontScale }
                                    Item { Layout.fillWidth: true }
                                    Text {
                                        text: root.dashboardCount("goodCondition") + "  ·  "
                                              + root.dashboardPercent("goodCondition")
                                        color: assetBackend.themeColor("#D7E2F1", assetBackend.theme)
                                        Layout.preferredWidth: 104
                                        horizontalAlignment: Text.AlignRight
                                        font.pixelSize: 12 * assetBackend.fontScale
                                        font.weight: Font.DemiBold
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 8
                                    radius: 4
                                    color: assetBackend.themeColor("#293A4B5B", assetBackend.theme)
                                    clip: true
                                    Rectangle {
                                        width: parent.width * root.conditionRatio("goodCondition")
                                        height: parent.height
                                        radius: 4
                                        color: assetBackend.themeColor("#68D9B0", assetBackend.theme)
                                    }
                                }
                            }

                            // FAIR CONDITION
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { text: assetBackend.translateText("Fair", assetBackend.language); color: assetBackend.themeColor("#FFFFFF", assetBackend.theme); font.pixelSize: 12 * assetBackend.fontScale }
                                    Item { Layout.fillWidth: true }
                                    Text {
                                        text: root.dashboardCount("fairCondition") + "  ·  "
                                              + root.dashboardPercent("fairCondition")
                                        color: assetBackend.themeColor("#D7E2F1", assetBackend.theme)
                                        Layout.preferredWidth: 104
                                        horizontalAlignment: Text.AlignRight
                                        font.pixelSize: 12 * assetBackend.fontScale
                                        font.weight: Font.DemiBold
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 8
                                    radius: 4
                                    color: assetBackend.themeColor("#293A4B5B", assetBackend.theme)
                                    clip: true
                                    Rectangle {
                                        width: parent.width * root.conditionRatio("fairCondition")
                                        height: parent.height
                                        radius: 4
                                        color: assetBackend.themeColor("#E7B66E", assetBackend.theme)
                                    }
                                }
                            }

                            // POOR / DAMAGED CONDITION
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { text: assetBackend.translateText("Poor / damaged", assetBackend.language); color: assetBackend.themeColor("#FFFFFF", assetBackend.theme); font.pixelSize: 12 * assetBackend.fontScale }
                                    Item { Layout.fillWidth: true }
                                    Text {
                                        text: root.dashboardCount("attentionCondition") + "  ·  "
                                              + root.dashboardPercent("attentionCondition")
                                        color: assetBackend.themeColor("#D7E2F1", assetBackend.theme)
                                        Layout.preferredWidth: 104
                                        horizontalAlignment: Text.AlignRight
                                        font.pixelSize: 12 * assetBackend.fontScale
                                        font.weight: Font.DemiBold
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 8
                                    radius: 4
                                    color: assetBackend.themeColor("#293A4B5B", assetBackend.theme)
                                    clip: true
                                    Rectangle {
                                        width: parent.width * root.conditionRatio("attentionCondition")
                                        height: parent.height
                                        radius: 4
                                        color: assetBackend.themeColor("#E17E91", assetBackend.theme)
                                    }
                                }
                            }

                            // OTHER / UNCLASSIFIED CONDITION
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { text: assetBackend.translateText("Other / unclassified", assetBackend.language); color: assetBackend.themeColor("#FFFFFF", assetBackend.theme); font.pixelSize: 12 * assetBackend.fontScale }
                                    Item { Layout.fillWidth: true }
                                    Text {
                                        text: root.dashboardCount("otherCondition") + "  ·  "
                                              + root.dashboardPercent("otherCondition")
                                        color: assetBackend.themeColor("#D7E2F1", assetBackend.theme)
                                        Layout.preferredWidth: 104
                                        horizontalAlignment: Text.AlignRight
                                        font.pixelSize: 12 * assetBackend.fontScale
                                        font.weight: Font.DemiBold
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 8
                                    radius: 4
                                    color: assetBackend.themeColor("#293A4B5B", assetBackend.theme)
                                    clip: true
                                    Rectangle {
                                        width: parent.width * root.conditionRatio("otherCondition")
                                        height: parent.height
                                        radius: 4
                                        color: assetBackend.themeColor("#83CFFF", assetBackend.theme)
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            Text {
                                text: root.dashboardData.success
                                      ? "Based on " + root.dashboardCount("totalAssets") + " registered assets"
                                      : "Dashboard data unavailable"
                                color: assetBackend.themeColor("#D0D9E8", assetBackend.theme)
                                font.pixelSize: 10 * assetBackend.fontScale
                            }
                        }
                    }

                    // ALL ASSETS NEEDING ATTENTION - INDEPENDENT SCROLL LIST
                    GlassPanel {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumWidth: 300
                        backdropSource: backgroundScene
                        glassTint: 0.14

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 19
                            spacing: 11

                            RowLayout {
                                Layout.fillWidth: true
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text {
                                        text: assetBackend.translateText("Assets needing attention", assetBackend.language)
                                        color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                                        font.pixelSize: 19 * assetBackend.fontScale
                                        font.weight: Font.DemiBold
                                    }
                                    Text {
                                        text: assetBackend.translateText("All assets flagged by status or condition", assetBackend.language)
                                        color: assetBackend.themeColor("#E0E8F5", assetBackend.theme)
                                        font.pixelSize: 11 * assetBackend.fontScale
                                        elide: Text.ElideRight
                                    }
                                }
                                Text {
                                    text: root.dashboardData.success
                                          ? root.dashboardCount("needsAttention") + " ITEMS"
                                          : "—"
                                    color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                                    font.pixelSize: 10 * assetBackend.fontScale
                                    font.weight: Font.Bold
                                    font.letterSpacing: 0.5
                                }
                                Text {
                                    visible: root.dashboardData.success
                                             && Number(root.dashboardData.needsAttention || 0) > 0
                                    text: assetBackend.translateText("VIEW ALL  ›", assetBackend.language)
                                    color: assetBackend.themeColor("#A9DFFF", assetBackend.theme)
                                    font.pixelSize: 9 * assetBackend.fontScale
                                    font.weight: Font.Bold
                                    font.letterSpacing: 0.35
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.openAttentionAssets()
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: assetBackend.themeColor("#45FFFFFF", assetBackend.theme)
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true

                                ListView {
                                    id: dashboardAttentionList
                                    anchors.fill: parent
                                    clip: true
                                    spacing: 8
                                    boundsBehavior: Flickable.StopAtBounds
                                    model: root.dashboardData.success
                                           ? (root.dashboardData.attentionAssets || [])
                                           : []

                                    ScrollBar.vertical: NeonScrollBar { }

                                    delegate: Rectangle {
                                        required property var modelData
                                        width: dashboardAttentionList.width - 8
                                        height: (76 * assetBackend.fontScale)
                                        radius: 11
                                        color: attentionRowMouse.containsMouse
                                               ? "#2CFFFFFF" : "#18FFFFFF"
                                        border.width: 1
                                        border.color: attentionRowMouse.containsMouse
                                                       ? "#55FFFFFF" : "#22FFFFFF"

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 11
                                            anchors.rightMargin: 11
                                            spacing: 10

                                            Rectangle {
                                                Layout.preferredWidth: 35
                                                Layout.preferredHeight: (35 * assetBackend.fontScale)
                                                radius: 10
                                                color: assetBackend.themeColor("#263D6490", assetBackend.theme)
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: assetBackend.translateText("⚙", assetBackend.language)
                                                    color: root.maintenanceStatusColor(modelData.status)
                                                    font.pixelSize: 17 * assetBackend.fontScale
                                                }
                                            }

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2
                                                Text {
                                                    Layout.fillWidth: true
                                                    text: modelData.asset_name || "Unnamed asset"
                                                    color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                                                    font.pixelSize: 13 * assetBackend.fontScale
                                                    font.weight: Font.DemiBold
                                                    elide: Text.ElideRight
                                                }
                                                Text {
                                                    Layout.fillWidth: true
                                                    text: assetBackend.translateText("Condition: ", assetBackend.language) + (modelData.asset_condition || "Unknown")
                                                          + "  ·  " + (modelData.category || "Uncategorized")
                                                    color: assetBackend.themeColor("#E0E8F5", assetBackend.theme)
                                                    font.pixelSize: 10 * assetBackend.fontScale
                                                    elide: Text.ElideRight
                                                }
                                                Text {
                                                    Layout.fillWidth: true
                                                    text: (modelData.asset_code || "—")
                                                          + "  ·  " + (modelData.building || "Not assigned")
                                                    color: assetBackend.themeColor("#AFC0D5", assetBackend.theme)
                                                    font.pixelSize: 9 * assetBackend.fontScale
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            Rectangle {
                                                Layout.preferredWidth: 105
                                                Layout.preferredHeight: (26 * assetBackend.fontScale)
                                                radius: 13
                                                color: assetBackend.themeColor("#20FFFFFF", assetBackend.theme)
                                                border.width: 1
                                                border.color: assetBackend.themeColor("#35FFFFFF", assetBackend.theme)
                                                Text {
                                                    anchors.centerIn: parent
                                                    width: parent.width - 10
                                                    text: modelData.status || "Needs review"
                                                    color: root.maintenanceStatusColor(modelData.status)
                                                    font.pixelSize: 9 * assetBackend.fontScale
                                                    font.weight: Font.DemiBold
                                                    horizontalAlignment: Text.AlignHCenter
                                                    elide: Text.ElideRight
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: attentionRowMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.openAttentionAssets(Number(modelData.asset_id || 0))
                                        }
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    width: parent.width * 0.78
                                    visible: root.dashboardData.success
                                             && (!root.dashboardData.attentionAssets
                                                 || root.dashboardData.attentionAssets.length === 0)
                                    text: assetBackend.translateText("No assets currently need attention.", assetBackend.language)
                                    color: assetBackend.themeColor("#D0D9E8", assetBackend.theme)
                                    font.pixelSize: 13 * assetBackend.fontScale
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.WordWrap
                                }

                                Text {
                                    anchors.centerIn: parent
                                    width: parent.width * 0.88
                                    visible: !root.dashboardData.success
                                    text: assetBackend.translateText("Unable to load dashboard records. Check the Python console for the database error.", assetBackend.language)
                                    color: assetBackend.themeColor("#F0B4BC", assetBackend.theme)
                                    font.pixelSize: 11 * assetBackend.fontScale
                                    wrapMode: Text.WordWrap
                                    horizontalAlignment: Text.AlignHCenter
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: (22 * assetBackend.fontScale)

                    Text {
                        text: assetBackend.applicationName + "  |  Asset Management System"
                        color: assetBackend.themeColor("#D0D9E8", assetBackend.theme)
                        font.pixelSize: 11 * assetBackend.fontScale
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: root.dashboardData.success ? "Live SQLite data · refreshes after asset and maintenance changes" : "Dashboard data unavailable · check database connection"
                        color: assetBackend.themeColor("#D0D9E8", assetBackend.theme)
                        font.pixelSize: 11 * assetBackend.fontScale
                    }
                }
            }

            // ASSET REGISTRY PAGE

            AssetRegistry {
                id: assetRegistryPage

                Layout.fillWidth: true
                Layout.fillHeight: true

                backend: assetBackend
                backdropSource: backgroundScene
            }

            // NEEDS ATTENTION PAGE
            NeedsAttention {
                id: attentionPage

                Layout.fillWidth: true
                Layout.fillHeight: true

                backend: assetBackend
                backdropSource: backgroundScene

                onBackRequested: root.activeSection = "Overview"
            }

            MaintenancePage {
                id: maintenancePage

                Layout.fillWidth: true
                Layout.fillHeight: true

                backend: assetBackend
                backdropSource: backgroundScene

                onBackRequested: root.activeSection = "Overview"
            }

            SettingsPage {
                id: settingsPage
                Layout.fillWidth: true
                Layout.fillHeight: true
                backend: assetBackend
                backdropSource: backgroundScene
            }

            LocationsPage {
                id: locationsPage
                Layout.fillWidth: true
                Layout.fillHeight: true
                backend: assetBackend
                backdropSource: backgroundScene
            }

        }
    }

    } // workspace

    // Welcome and administrator sign-in experience.
    Item {
        id: loginLayer
        anchors.fill: parent
        visible: !root.authenticated && !root.firstInstallation
        clip: true

        // Reuse the exact animated Aurora glass background from the main workspace.
        AuroraBackground {
            id: loginBackground
            anchors.fill: parent
        }

        Rectangle {
            anchors.fill: parent
            color: "#080D1B"
            opacity: 0.16
        }

        ColumnLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width - 48, 440)
            spacing: 18

            ColumnLayout {
                id: welcomeHeader
                Layout.fillWidth: true
                spacing: 8
                opacity: 1
                property real slideOffset: 0
                transform: Translate { y: welcomeHeader.slideOffset }
                Behavior on slideOffset { NumberAnimation { duration: 850; easing.type: Easing.InOutCubic } }
                Behavior on opacity { NumberAnimation { duration: 500 } }

                Image {
                    id: welcomeUniversityCrest
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 94 * assetBackend.fontScale
                    Layout.preferredHeight: 128 * assetBackend.fontScale
                    source: "assets/images/bubt_crest.png"
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    mipmap: true
                    asynchronous: false
                }
                Text {
                    Layout.fillWidth: true
                    text: "BUBTAms"
                    color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                    font.pixelSize: 32 * assetBackend.fontScale
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                }
                Text {
                    Layout.fillWidth: true
                    text: "ASSET MANAGEMENT SYSTEM"
                    color: assetBackend.themeColor("#8DEAF4", assetBackend.theme)
                    font.pixelSize: 10 * assetBackend.fontScale
                    font.letterSpacing: 2.1
                    horizontalAlignment: Text.AlignHCenter
                }
                Text {
                    Layout.fillWidth: true
                    text: "Welcome to " + assetBackend.applicationName
                    color: assetBackend.themeColor("#D7E7F2", assetBackend.theme)
                    font.pixelSize: 16 * assetBackend.fontScale
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            GlassPanel {
                id: loginCard
                Layout.fillWidth: true
                Layout.preferredHeight: 390 * assetBackend.fontScale
                radius: 22
                backdropSource: loginBackground
                glassTint: 0.13
                blurAmount: 0.72
                sheen: 0.96
                showEdge: true
                opacity: 0
                property real slideOffset: 34
                transform: Translate { y: loginCard.slideOffset }
                Behavior on opacity { NumberAnimation { duration: 650; easing.type: Easing.OutCubic } }
                Behavior on slideOffset { NumberAnimation { duration: 750; easing.type: Easing.OutCubic } }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 26
                    spacing: 12

                    Text {
                        Layout.fillWidth: true
                        text: root.firstTimeLogin ? "Create Administrator Login" : "Welcome Back"
                        color: assetBackend.themeColor("#FFFFFF", assetBackend.theme)
                        font.pixelSize: 22 * assetBackend.fontScale
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.firstTimeLogin ? "Set a password for your administrator account" : "Sign in to continue to your workspace"
                        color: assetBackend.themeColor("#BBD1E0", assetBackend.theme)
                        font.pixelSize: 12 * assetBackend.fontScale
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }

                    Text { text: "USERNAME"; color: assetBackend.themeColor("#CDE2ED", assetBackend.theme); font.pixelSize: 10 * assetBackend.fontScale; font.bold: true; font.letterSpacing: 1 }
                    TextField {
                        id: usernameField
                        Layout.fillWidth: true
                        Layout.preferredHeight: 48
                        text: assetBackend.getAdminProfile().username || "admin"
                        placeholderText: "Enter your username"
                        color: assetBackend.themeColor("#F1F6FF", assetBackend.theme)
                        placeholderTextColor: "#AABBD2"
                        font.pixelSize: 13 * assetBackend.fontScale
                        leftPadding: 14
                        background: Rectangle { radius: 11; color: usernameField.activeFocus ? "#2AFFFFFF" : "#18FFFFFF"; border.width: 1; border.color: usernameField.activeFocus ? "#9ACFFFFF" : "#45FFFFFF" }
                    }

                    Text { text: "PASSWORD"; color: assetBackend.themeColor("#CDE2ED", assetBackend.theme); font.pixelSize: 10 * assetBackend.fontScale; font.bold: true; font.letterSpacing: 1 }
                    TextField {
                        id: passwordField
                        Layout.fillWidth: true
                        Layout.preferredHeight: 48
                        placeholderText: root.firstTimeLogin ? "Create a password (at least 6 characters)" : "Enter your password"
                        echoMode: TextInput.Password
                        color: assetBackend.themeColor("#F1F6FF", assetBackend.theme)
                        placeholderTextColor: "#AABBD2"
                        font.pixelSize: 13 * assetBackend.fontScale
                        leftPadding: 14
                        onAccepted: loginButton.click()
                        background: Rectangle { radius: 11; color: passwordField.activeFocus ? "#2AFFFFFF" : "#18FFFFFF"; border.width: 1; border.color: passwordField.activeFocus ? "#9ACFFFFF" : "#45FFFFFF" }
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: root.loginMessage.length > 0
                        text: root.loginMessage
                        color: "#FFB5BE"
                        font.pixelSize: 11 * assetBackend.fontScale
                        wrapMode: Text.WordWrap
                    }

                    Button {
                        id: loginButton
                        Layout.fillWidth: true
                        Layout.preferredHeight: 49
                        text: root.firstTimeLogin ? "CREATE LOGIN & CONTINUE" : "LOGIN"
                        enabled: !root.loginBusy
                        onClicked: {
                            root.loginBusy = true
                            var result = root.firstTimeLogin
                                ? assetBackend.initializeAdminLogin(usernameField.text, passwordField.text)
                                : assetBackend.authenticateAdmin(usernameField.text, passwordField.text)
                            root.loginBusy = false
                            if (result.success) {
                                root.loginMessage = ""
                                root.authenticated = true
                                root.refreshDashboardData()
                                var startup = assetBackend.getSettings().default_dashboard || "Overview"
                                root.activeSection = startup === "Asset Registry" ? "Asset Registry" : "Overview"
                            } else {
                                if (result.setup_required)
                                    root.firstTimeLogin = true
                                root.loginMessage = result.message || "Unable to sign in."
                            }
                        }
                        contentItem: Text {
                            text: loginButton.text
                            color: "#062238"
                            font.pixelSize: 12 * assetBackend.fontScale
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 11
                            gradient: Gradient {
                                GradientStop { position: 0; color: "#75EAF2" }
                                GradientStop { position: 1; color: "#39BBD7" }
                            }
                        }
                    }
                    Text {
                        Layout.fillWidth: true
                        text: "SECURE LOCAL ADMINISTRATOR ACCESS"
                        color: assetBackend.themeColor("#86AFC4", assetBackend.theme)
                        font.pixelSize: 9 * assetBackend.fontScale
                        font.letterSpacing: 1.1
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }
        }

        Timer {
            interval: 1650
            running: loginLayer.visible
            repeat: false
            onTriggered: {
                welcomeHeader.slideOffset = -24
                welcomeHeader.opacity = 0.78
                loginCard.opacity = 1
                loginCard.slideOffset = 0
            }
        }
    }

    // First-installation welcome and setup are rendered inside this same
    // QQuickView. Opacity crossfades prevent a second window or hard swap.
    Item {
        id: firstBootLayer
        anchors.fill: parent
        z: 1000
        visible: root.bootVisible || opacity > 0.001
        opacity: root.bootVisible ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 1050; easing.type: Easing.InOutCubic } }

        BootScreen {
            anchors.fill: parent
            onFinished: {
                root.bootVisible = false
                root.setupVisible = true
            }
        }
    }

    Item {
        id: firstSetupLayer
        anchors.fill: parent
        z: 999
        visible: root.setupVisible || opacity > 0.001
        opacity: root.setupVisible ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 1050; easing.type: Easing.InOutCubic } }

        FirstRunSetup {
            anchors.fill: parent
            onSetupCompleted: {
                root.setupVisible = false
                root.firstInstallation = false
                root.firstTimeLogin = false
                root.loginMessage = ""
                root.authenticated = true
                root.refreshDashboardData()
                var startup = assetBackend.getSettings().default_dashboard || "Overview"
                root.activeSection = startup === "Asset Registry" ? "Asset Registry" : "Overview"
            }
        }
    }

}