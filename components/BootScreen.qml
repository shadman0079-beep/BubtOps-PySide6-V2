import QtQuick

Item {
    id: root
    signal finished()

    width: 1280
    height: 720

    property int stage: 0
    property string headline: "Hi."
    property string subtitle: "Welcome to BUBTAMS."
    property real lightLevel: 0.0

    // Deep black/navy base. The light images are pre-rendered defocused bokeh,
    // not drawn shapes, so there are no capsule, ribbon, or polygon edges.
    Rectangle {
        anchors.fill: parent
        z: 0
        color: "#02040B"
    }

    Image {
        id: lightFieldA
        z: 1
        x: -root.width * 0.055
        y: -root.height * 0.055
        width: root.width * 1.11
        height: root.height * 1.11
        source: "../assets/boot/boot_bokeh_a.png"
        sourceSize.width: 1920
        sourceSize.height: 1080
        fillMode: Image.PreserveAspectCrop
        smooth: true
        mipmap: true
        cache: true
        asynchronous: false
        opacity: root.lightLevel

        property real driftX: 0
        property real driftY: 0
        property real zoom: 1.015

        transform: [
            Translate { x: lightFieldA.driftX; y: lightFieldA.driftY },
            Scale {
                origin.x: lightFieldA.width / 2
                origin.y: lightFieldA.height / 2
                xScale: lightFieldA.zoom
                yScale: lightFieldA.zoom
            }
        ]

        SequentialAnimation on zoom {
            running: true
            loops: Animation.Infinite
            NumberAnimation { to: 1.055; duration: 46000; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.015; duration: 46000; easing.type: Easing.InOutSine }
        }
        SequentialAnimation on driftX {
            running: true
            loops: Animation.Infinite
            NumberAnimation { to: 19; duration: 52000; easing.type: Easing.InOutSine }
            NumberAnimation { to: -12; duration: 52000; easing.type: Easing.InOutSine }
        }
        SequentialAnimation on driftY {
            running: true
            loops: Animation.Infinite
            NumberAnimation { to: -11; duration: 57000; easing.type: Easing.InOutSine }
            NumberAnimation { to: 13; duration: 57000; easing.type: Easing.InOutSine }
        }
    }

    Image {
        id: lightFieldB
        z: 2
        x: -root.width * 0.06
        y: -root.height * 0.06
        width: root.width * 1.12
        height: root.height * 1.12
        source: "../assets/boot/boot_bokeh_b.png"
        sourceSize.width: 1920
        sourceSize.height: 1080
        fillMode: Image.PreserveAspectCrop
        smooth: true
        mipmap: true
        cache: true
        asynchronous: false
        opacity: root.lightLevel * blendAmount

        property real blendAmount: 0.10
        property real driftX: 0
        property real driftY: 0
        property real zoom: 1.035

        transform: [
            Translate { x: lightFieldB.driftX; y: lightFieldB.driftY },
            Scale {
                origin.x: lightFieldB.width / 2
                origin.y: lightFieldB.height / 2
                xScale: lightFieldB.zoom
                yScale: lightFieldB.zoom
            }
        ]

        SequentialAnimation on blendAmount {
            running: true
            loops: Animation.Infinite
            NumberAnimation { to: 0.42; duration: 31000; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.10; duration: 33000; easing.type: Easing.InOutSine }
        }
        SequentialAnimation on zoom {
            running: true
            loops: Animation.Infinite
            NumberAnimation { to: 1.075; duration: 51000; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.035; duration: 51000; easing.type: Easing.InOutSine }
        }
        SequentialAnimation on driftX {
            running: true
            loops: Animation.Infinite
            NumberAnimation { to: -17; duration: 59000; easing.type: Easing.InOutSine }
            NumberAnimation { to: 14; duration: 59000; easing.type: Easing.InOutSine }
        }
        SequentialAnimation on driftY {
            running: true
            loops: Animation.Infinite
            NumberAnimation { to: 12; duration: 63000; easing.type: Easing.InOutSine }
            NumberAnimation { to: -14; duration: 63000; easing.type: Easing.InOutSine }
        }
    }

    // Bring the lights up from black, then let them breathe very subtly.
    SequentialAnimation {
        running: true
        PauseAnimation { duration: 350 }
        NumberAnimation {
            target: root
            property: "lightLevel"
            to: 0.96
            duration: 7200
            easing.type: Easing.InOutSine
        }
        SequentialAnimation {
            loops: Animation.Infinite
            NumberAnimation {
                target: root
                property: "lightLevel"
                to: 0.84
                duration: 26000
                easing.type: Easing.InOutSine
            }
            NumberAnimation {
                target: root
                property: "lightLevel"
                to: 0.96
                duration: 29000
                easing.type: Easing.InOutSine
            }
        }
    }

    // Soft dark veil keeps the center calm and protects text contrast.
    Rectangle {
        anchors.fill: parent
        z: 3
        color: "#020611"
        opacity: 0.12
    }

    Column {
        id: textBlock
        z: 4
        anchors.centerIn: parent
        width: Math.min(parent.width - 80, 900)
        spacing: 22

        Text {
            id: brand
            anchors.horizontalCenter: parent.horizontalCenter
            text: "B U B T A M S"
            color: "#E5F5FF"
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: Font.DemiBold
            font.letterSpacing: 4
            opacity: 0.0
            NumberAnimation on opacity {
                running: true
                to: 0.78
                duration: 1900
                easing.type: Easing.InOutCubic
            }
        }

        Item {
            width: parent.width
            height: 112

            Text {
                id: title
                anchors.centerIn: parent
                text: root.headline
                color: "#F5FBFF"
                font.family: "Inter"
                font.pixelSize: root.stage === 0 ? 62 : 42
                font.weight: Font.Light
                horizontalAlignment: Text.AlignHCenter
                opacity: 0.0
                property real rise: 10.0
                transform: Translate { y: title.rise }
            }
        }

        Text {
            id: subtitle
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            text: root.subtitle
            color: "#DCEEFF"
            font.family: "Inter"
            font.pixelSize: 17
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            opacity: 0.0
            property real rise: 8.0
            transform: Translate { y: subtitle.rise }
        }
    }

    ParallelAnimation {
        id: openingTextFade
        running: true
        PauseAnimation { duration: 2700 }
        ParallelAnimation {
            NumberAnimation { target: title; property: "opacity"; to: 1.0; duration: 2100; easing.type: Easing.InOutCubic }
            NumberAnimation { target: title; property: "rise"; to: 0; duration: 2300; easing.type: Easing.OutCubic }
            NumberAnimation { target: subtitle; property: "opacity"; to: 0.90; duration: 2450; easing.type: Easing.InOutCubic }
            NumberAnimation { target: subtitle; property: "rise"; to: 0; duration: 2500; easing.type: Easing.OutCubic }
        }
    }

    Text {
        id: footer
        z: 4
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 30
        text: "UNIVERSITY ASSET MANAGEMENT SYSTEM"
        color: "#BCD9F5"
        font.family: "Inter"
        font.pixelSize: 9
        font.letterSpacing: 2.5
        opacity: 0.0
        NumberAnimation on opacity {
            running: true
            to: 0.72
            duration: 2200
            easing.type: Easing.InOutCubic
        }
    }

    SequentialAnimation {
        id: messageTransition
        ParallelAnimation {
            NumberAnimation { target: title; property: "opacity"; to: 0.0; duration: 1050; easing.type: Easing.InOutCubic }
            NumberAnimation { target: subtitle; property: "opacity"; to: 0.0; duration: 950; easing.type: Easing.InOutCubic }
            NumberAnimation { target: title; property: "rise"; to: -10; duration: 1050; easing.type: Easing.InOutCubic }
            NumberAnimation { target: subtitle; property: "rise"; to: -7; duration: 950; easing.type: Easing.InOutCubic }
        }
        ScriptAction {
            script: {
                if (root.stage === 0) {
                    root.stage = 1
                    root.headline = "We're getting things ready."
                    root.subtitle = "Preparing your BUBTAMS workspace..."
                } else if (root.stage === 1) {
                    root.stage = 2
                    root.headline = "Just a moment."
                    root.subtitle = "Preparing your first-time setup."
                } else if (root.stage === 2) {
                    root.stage = 3
                    root.headline = "All done."
                    root.subtitle = "Your workspace is ready. Welcome to BUBTAMS."
                }
                title.rise = 12
                subtitle.rise = 9
            }
        }
        ParallelAnimation {
            NumberAnimation { target: title; property: "opacity"; to: 1.0; duration: 1750; easing.type: Easing.OutCubic }
            NumberAnimation { target: subtitle; property: "opacity"; to: 0.90; duration: 1900; easing.type: Easing.OutCubic }
            NumberAnimation { target: title; property: "rise"; to: 0; duration: 1850; easing.type: Easing.OutCubic }
            NumberAnimation { target: subtitle; property: "rise"; to: 0; duration: 2000; easing.type: Easing.OutCubic }
        }
    }

    Timer {
        id: stageTimer
        interval: 6500
        repeat: true
        running: true
        onTriggered: {
            if (root.stage < 3)
                messageTransition.start()
            else
                stop()
        }
    }

    Timer {
        id: finishTimer
        interval: 2100
        repeat: false
        onTriggered: root.finished()
    }

    onStageChanged: {
        if (stage === 3)
            finishTimer.start()
    }
}
