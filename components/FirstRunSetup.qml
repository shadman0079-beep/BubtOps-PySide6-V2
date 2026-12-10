import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

Item {
    id: root
    anchors.fill: parent

    signal setupCompleted()

    property string feedback: ""
    property bool saving: false
    property real entrance: 20

    opacity: 1
    transform: Translate { y: root.entrance }
    Behavior on opacity {
        NumberAnimation { duration: 950; easing.type: Easing.InOutCubic }
    }
    Behavior on entrance {
        NumberAnimation { duration: 1050; easing.type: Easing.OutCubic }
    }

    AuroraBackground {
        id: setupBackdrop
        anchors.fill: parent
    }

    Rectangle {
        anchors.fill: parent
        color: "#030508"
        opacity: 0.48
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - 64, 1040)
        spacing: 12

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5

            Text {
                Layout.fillWidth: true
                text: "WELCOME TO BUBTAMS"
                color: "#A9E7F2"
                font.family: "Inter"
                font.pixelSize: 10
                font.letterSpacing: 3.2
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                Layout.fillWidth: true
                text: "Let's make it yours."
                color: "#F4F7FA"
                font.family: "Inter"
                font.pixelSize: 32
                font.weight: Font.Light
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                Layout.fillWidth: true
                text: "Set up your administrator profile and workspace preferences."
                color: "#B8C5D1"
                font.family: "Inter"
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
            }
        }

        GlassPanel {
            id: setupPanel
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(500, Math.max(410, parent.height - 190))
            radius: 26
            backdropSource: setupBackdrop
            glassTint: 0.14
            blurAmount: 0.82
            sheen: 0.95
            showEdge: true

            RowLayout {
                anchors.fill: parent
                anchors.margins: 26
                spacing: 24

                // Administrator profile
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    spacing: 7

                    Text {
                        text: "ADMINISTRATOR"
                        color: "#91DCEB"
                        font.pixelSize: 10
                        font.bold: true
                        font.letterSpacing: 1.7
                    }

                    Text {
                        text: "Create your local admin account"
                        color: "#F4F7FA"
                        font.pixelSize: 17
                        font.weight: Font.DemiBold
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Text {
                        text: "These details stay on this computer. Your password is stored as a secure hash."
                        color: "#B8C5D1"
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Item { Layout.preferredHeight: 2 }

                    Text {
                        text: "ADMIN NAME"
                        color: "#D5E0EA"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    TextField {
                        id: adminName
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        text: "Administrator"
                        placeholderText: "Your name"
                        color: "#F5F8FC"
                        placeholderTextColor: "#91A0B0"
                        leftPadding: 13
                        font.pixelSize: 12
                        background: Rectangle {
                            radius: 11
                            color: adminName.activeFocus ? "#27FFFFFF" : "#16FFFFFF"
                            border.color: adminName.activeFocus ? "#9ADBEA" : "#45FFFFFF"
                            Behavior on color { ColorAnimation { duration: 180 } }
                            Behavior on border.color { ColorAnimation { duration: 180 } }
                        }
                    }

                    Text {
                        text: "USERNAME"
                        color: "#D5E0EA"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    TextField {
                        id: username
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        text: "admin"
                        placeholderText: "Choose a username"
                        color: "#F5F8FC"
                        placeholderTextColor: "#91A0B0"
                        leftPadding: 13
                        font.pixelSize: 12
                        background: Rectangle {
                            radius: 11
                            color: username.activeFocus ? "#27FFFFFF" : "#16FFFFFF"
                            border.color: username.activeFocus ? "#9ADBEA" : "#45FFFFFF"
                            Behavior on color { ColorAnimation { duration: 180 } }
                            Behavior on border.color { ColorAnimation { duration: 180 } }
                        }
                    }

                    Text {
                        text: "PASSWORD"
                        color: "#D5E0EA"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    TextField {
                        id: password
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        placeholderText: "At least 8 characters"
                        echoMode: TextInput.Password
                        color: "#F5F8FC"
                        placeholderTextColor: "#91A0B0"
                        leftPadding: 13
                        font.pixelSize: 12
                        background: Rectangle {
                            radius: 11
                            color: password.activeFocus ? "#27FFFFFF" : "#16FFFFFF"
                            border.color: password.activeFocus ? "#9ADBEA" : "#45FFFFFF"
                            Behavior on color { ColorAnimation { duration: 180 } }
                            Behavior on border.color { ColorAnimation { duration: 180 } }
                        }
                    }

                    Text {
                        text: "CONFIRM PASSWORD"
                        color: "#D5E0EA"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    TextField {
                        id: confirmPassword
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        placeholderText: "Enter the password again"
                        echoMode: TextInput.Password
                        color: "#F5F8FC"
                        placeholderTextColor: "#91A0B0"
                        leftPadding: 13
                        font.pixelSize: 12
                        background: Rectangle {
                            radius: 11
                            color: confirmPassword.activeFocus ? "#27FFFFFF" : "#16FFFFFF"
                            border.color: confirmPassword.activeFocus ? "#9ADBEA" : "#45FFFFFF"
                            Behavior on color { ColorAnimation { duration: 180 } }
                            Behavior on border.color { ColorAnimation { duration: 180 } }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                Rectangle {
                    Layout.fillHeight: true
                    width: 1
                    color: "#28FFFFFF"
                }

                // Workspace preferences
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 0.94
                    spacing: 8

                    Text {
                        text: "WORKSPACE PREFERENCES"
                        color: "#91DCEB"
                        font.pixelSize: 10
                        font.bold: true
                        font.letterSpacing: 1.7
                    }

                    Text {
                        text: "Your comfort, your workspace"
                        color: "#F4F7FA"
                        font.pixelSize: 17
                        font.weight: Font.DemiBold
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Text {
                        text: "You can change these preferences later in Settings."
                        color: "#B8C5D1"
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Item { Layout.preferredHeight: 2 }

                    Text {
                        text: "LANGUAGE"
                        color: "#D5E0EA"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    ComboBox {
                        id: languageBox
                        Layout.fillWidth: true
                        Layout.preferredHeight: 39
                        model: ["English", "Bangla"]
                        currentIndex: 0
                        contentItem: Text {
                            leftPadding: 12
                            rightPadding: 28
                            text: languageBox.displayText
                            color: "#F5F8FC"
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                        indicator: Text {
                            x: languageBox.width - width - 14
                            y: (languageBox.height - height) / 2
                            text: "⌄"
                            color: "#DCEAF2"
                            font.pixelSize: 19
                        }
                        background: Rectangle {
                            radius: 11
                            color: "#16FFFFFF"
                            border.color: languageBox.activeFocus ? "#9ADBEA" : "#45FFFFFF"
                        }
                    }

                    Text {
                        text: "APPEARANCE"
                        color: "#D5E0EA"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    ComboBox {
                        id: themeBox
                        Layout.fillWidth: true
                        Layout.preferredHeight: 39
                        model: ["Dark Glass", "Light Mode", "System Mode"]
                        currentIndex: 0
                        contentItem: Text {
                            leftPadding: 12
                            rightPadding: 28
                            text: themeBox.displayText
                            color: "#F5F8FC"
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                        indicator: Text {
                            x: themeBox.width - width - 14
                            y: (themeBox.height - height) / 2
                            text: "⌄"
                            color: "#DCEAF2"
                            font.pixelSize: 19
                        }
                        background: Rectangle {
                            radius: 11
                            color: "#16FFFFFF"
                            border.color: themeBox.activeFocus ? "#9ADBEA" : "#45FFFFFF"
                        }
                    }

                    Text {
                        text: "DATE FORMAT"
                        color: "#D5E0EA"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    ComboBox {
                        id: dateBox
                        Layout.fillWidth: true
                        Layout.preferredHeight: 39
                        model: ["YYYY-MM-DD", "DD-MM-YYYY", "MM-DD-YYYY"]
                        currentIndex: 0
                        contentItem: Text {
                            leftPadding: 12
                            rightPadding: 28
                            text: dateBox.displayText
                            color: "#F5F8FC"
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                        }
                        indicator: Text {
                            x: dateBox.width - width - 14
                            y: (dateBox.height - height) / 2
                            text: "⌄"
                            color: "#DCEAF2"
                            font.pixelSize: 19
                        }
                        background: Rectangle {
                            radius: 11
                            color: "#16FFFFFF"
                            border.color: dateBox.activeFocus ? "#9ADBEA" : "#45FFFFFF"
                        }
                    }

                    Text {
                        text: "DEFAULT PAGE"
                        color: "#D5E0EA"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    ComboBox {
                        id: dashboardBox
                        Layout.fillWidth: true
                        Layout.preferredHeight: 39
                        model: ["Overview", "Asset Registry"]
                        currentIndex: 0
                        contentItem: Text {
                            leftPadding: 12
                            rightPadding: 28
                            text: dashboardBox.displayText
                            color: "#F5F8FC"
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                        }
                        indicator: Text {
                            x: dashboardBox.width - width - 14
                            y: (dashboardBox.height - height) / 2
                            text: "⌄"
                            color: "#DCEAF2"
                            font.pixelSize: 19
                        }
                        background: Rectangle {
                            radius: 11
                            color: "#16FFFFFF"
                            border.color: dashboardBox.activeFocus ? "#9ADBEA" : "#45FFFFFF"
                        }
                    }

                    Item { Layout.fillHeight: true }

                    Text {
                        Layout.fillWidth: true
                        visible: root.feedback.length > 0
                        text: root.feedback
                        color: "#FFB9C2"
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                    }

                    Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 46
                        enabled: !root.saving
                        text: root.saving ? "SETTING UP..." : "COMPLETE SETUP"

                        onClicked: {
                            root.feedback = ""

                            if (!adminName.text.trim() || !username.text.trim()) {
                                root.feedback = "Please enter an admin name and username."
                                return
                            }
                            if (password.text.length < 8) {
                                root.feedback = "Use a password with at least 8 characters."
                                return
                            }
                            if (password.text !== confirmPassword.text) {
                                root.feedback = "The passwords do not match."
                                return
                            }

                            root.saving = true
                            var profile = assetBackend.saveAdminProfile({
                                "admin_name": adminName.text.trim(),
                                "username": username.text.trim(),
                                "password": password.text
                            })

                            if (!profile.success) {
                                root.feedback = profile.message || "Could not save the administrator profile."
                                root.saving = false
                                return
                            }

                            var settings = [
                                ["language", languageBox.currentText],
                                ["theme", themeBox.currentText],
                                ["date_format", dateBox.currentText],
                                ["default_dashboard", dashboardBox.currentText],
                                ["installation_completed", "1"]
                            ]

                            for (var i = 0; i < settings.length; ++i) {
                                var saved = assetBackend.saveSetting(settings[i][0], settings[i][1])
                                if (!saved.success) {
                                    root.feedback = saved.message || "Could not save workspace preferences."
                                    root.saving = false
                                    return
                                }
                            }

                            root.saving = false
                            root.setupCompleted()
                        }

                        contentItem: Text {
                            text: parent.text
                            color: "#062238"
                            font.pixelSize: 11
                            font.bold: true
                            font.letterSpacing: 1
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            radius: 14
                            gradient: Gradient {
                                GradientStop { position: 0; color: "#A2F0F4" }
                                GradientStop { position: 1; color: "#54C9DE" }
                            }
                            Behavior on opacity {
                                NumberAnimation { duration: 180 }
                            }
                        }
                    }
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: "BUBTAMS  •  LOCAL FIRST  •  YOUR DATA STAYS ON THIS DEVICE"
            color: "#8799A8"
            font.pixelSize: 9
            font.letterSpacing: 1.5
            horizontalAlignment: Text.AlignHCenter
        }
    }

    Component.onCompleted: {
        entrance = 0
        var profile = assetBackend.getAdminProfile()
        if (profile && profile.admin_name)
            adminName.text = profile.admin_name === "Administrator" ? "" : profile.admin_name
        if (profile && profile.username)
            username.text = profile.username === "admin" ? "" : profile.username
    }
}
