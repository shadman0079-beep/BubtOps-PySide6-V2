import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: page
    property var backend: null
    property Item backdropSource: null
    property var rows: []
    property var assets: []
    property string message: ""
    property bool success: true
    property int editingId: 0
    property var bulkTarget: null
    // shared column proportions for the table header and every row
    property var colRatios: [0.17, 0.09, 0.10, 0.15, 0.22, 0.27]

    function startEdit(row) {
        editingId = Number(row.location_id)
        buildingField.text = row.building || ""
        floorField.text = row.floor || ""
        roomField.text = row.room || ""
        message = ""
    }

    function cancelEdit() {
        editingId = 0
        buildingField.clear()
        floorField.clear()
        roomField.clear()
        message = ""
    }

    function openBulk(row) {
        refresh()
        bulkPopup.openFor(row)
    }

    function refresh() {
        if (!backend) return
        rows = backend.getLocationOverview()
        assets = backend.getAssets("", "", "", "")
        if (categoryCombo.count > 0 && categoryCombo.currentIndex < 0)
            categoryCombo.currentIndex = 0
    }

    function selectedAssetId() {
        if (assetCombo.currentIndex <= 0) return 0
        let selected = 0
        for (let i = 0; i < assets.length; ++i) {
            if (categoryCombo.currentText === "" || assets[i].category === categoryCombo.currentText) {
                ++selected
                if (selected === assetCombo.currentIndex)
                    return Number(assets[i].asset_id)
            }
        }
        return 0
    }

    Component.onCompleted: refresh()

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: false
            ColumnLayout {
                spacing: 3
                Text {
                    text: backend ? backend.translateText("Locations", backend.language) : "Locations"
                    color: backend ? backend.themeColor("#FFFFFF", backend.theme) : "white"
                    font.pixelSize: 29 * (backend ? backend.fontScale : 1)
                    font.bold: true
                }
                Text {
                    text: "Manage campus buildings, floors, rooms and assigned assets."
                    color: "#DCE8F6"
                    font.pixelSize: 13
                }
            }
            Item { Layout.fillWidth: true }
            GlassButton {
                label: "Refresh"
                backdropSource: page.backdropSource
                Layout.preferredWidth: 112
                Layout.preferredHeight: 40
                onClicked: { page.message = ""; refresh() }
            }
        }

        GlassPanel {
            Layout.fillWidth: true
            Layout.preferredHeight: 366
            Layout.minimumHeight: 366
            backdropSource: page.backdropSource
            glassTint: 0.10
            radius: 18

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                Text {
                    text: page.editingId > 0 ? "EDIT LOCATION" : "ADD LOCATION / ASSIGN ASSET"
                    color: "white"
                    font.pixelSize: 13
                    font.bold: true
                    font.letterSpacing: 1
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    columns: 2
                    columnSpacing: 16
                    rowSpacing: 8

                    Text { text: "Building"; color: "#E5EEF9"; font.pixelSize: 13; Layout.preferredWidth: 112; verticalAlignment: Text.AlignVCenter }
                    GlassField {
                        id: buildingField
                        Layout.fillWidth: true
                        placeholderText: "e.g. Academic Building 1"
                        selectByMouse: true
                    }

                    Text { text: "Floor No."; color: "#E5EEF9"; font.pixelSize: 13; Layout.preferredWidth: 112; verticalAlignment: Text.AlignVCenter }
                    GlassField {
                        id: floorField
                        Layout.fillWidth: true
                        placeholderText: "e.g. 3 / Ground"
                        selectByMouse: true
                    }

                    Text { text: "Room No."; color: "#E5EEF9"; font.pixelSize: 13; Layout.preferredWidth: 112; verticalAlignment: Text.AlignVCenter }
                    GlassField {
                        id: roomField
                        Layout.fillWidth: true
                        placeholderText: "e.g. 305"
                        selectByMouse: true
                    }

                    Text { text: "Asset Category"; color: "#E5EEF9"; font.pixelSize: 13; Layout.preferredWidth: 112; verticalAlignment: Text.AlignVCenter }
                    GlassCombo {
                        id: categoryCombo
                        Layout.fillWidth: true
                        enabled: page.editingId === 0
                        opacity: enabled ? 1.0 : 0.4
                        model: {
                            let values = []
                            for (let i = 0; i < assets.length; ++i) {
                                let category = String(assets[i].category || "").trim()
                                if (category !== "" && values.indexOf(category) < 0)
                                    values.push(category)
                            }
                            values.sort()
                            return values
                        }
                        onCurrentIndexChanged: assetCombo.currentIndex = 0
                    }

                    Text { text: "Asset Info"; color: "#E5EEF9"; font.pixelSize: 13; Layout.preferredWidth: 112; verticalAlignment: Text.AlignVCenter }
                    GlassCombo {
                        id: assetCombo
                        Layout.fillWidth: true
                        enabled: page.editingId === 0
                        opacity: enabled ? 1.0 : 0.4
                        model: {
                            let values = ["No asset assignment"]
                            for (let i = 0; i < assets.length; ++i) {
                                if (categoryCombo.currentText === "" || assets[i].category === categoryCombo.currentText) {
                                    let code = String(assets[i].asset_code || "")
                                    let name = String(assets[i].asset_name || "")
                                    values.push((code !== "" ? code + " — " : "") + name)
                                }
                            }
                            return values
                        }
                    }
                }

                Item { Layout.fillHeight: true; Layout.minimumHeight: 0 }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    Text {
                        Layout.fillWidth: true
                        text: page.message
                        color: page.success ? "#9DE8C2" : "#FFAAAA"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                    GlassButton {
                        visible: page.editingId > 0
                        label: "Cancel"
                        backdropSource: page.backdropSource
                        Layout.preferredWidth: 110
                        Layout.preferredHeight: 42
                        onClicked: page.cancelEdit()
                    }
                    GlassButton {
                        label: page.editingId > 0 ? "Update Location" : "Save Location"
                        primary: true
                        backdropSource: page.backdropSource
                        Layout.preferredWidth: page.editingId > 0 ? 170 : 150
                        Layout.preferredHeight: 42
                        onClicked: {
                            if (!backend) return
                            if (page.editingId > 0) {
                                let updated = backend.updateLocation(
                                    page.editingId,
                                    buildingField.text,
                                    floorField.text,
                                    roomField.text
                                )
                                if (updated.success) {
                                    page.cancelEdit()
                                    refresh()
                                }
                                page.success = updated.success
                                page.message = updated.message
                                return
                            }
                            let result = backend.saveLocation(
                                buildingField.text,
                                floorField.text,
                                roomField.text,
                                selectedAssetId()
                            )
                            page.success = result.success
                            page.message = result.message
                            if (result.success) {
                                buildingField.clear()
                                floorField.clear()
                                roomField.clear()
                                assetCombo.currentIndex = 0
                                refresh()
                            }
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: false
            Text {
                text: "LOCATION DIRECTORY"
                color: "white"
                font.pixelSize: 14
                font.bold: true
                font.letterSpacing: 1
            }
            Item { Layout.fillWidth: true }
            Text {
                text: rows.length + (rows.length === 1 ? " location" : " locations")
                color: "#DCE8F6"
                font.pixelSize: 12
            }
        }

        GlassPanel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 190
            backdropSource: page.backdropSource
            glassTint: 0.09
            radius: 18

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 0

                // Header and every data row share identical column proportions.
                RowLayout {
                    id: headerRow
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    Layout.preferredHeight: 38
                    spacing: 8

                    Repeater {
                        model: [
                            { label: "Building" },
                            { label: "Floor No." },
                            { label: "Room No." },
                            { label: "Asset Category" },
                            { label: "Asset Info" },
                            { label: "Action" }
                        ]
                        delegate: Text {
                            Layout.preferredWidth: locationList.width * page.colRatios[index] - 7
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true
                            text: modelData.label
                            color: "#A9DFFF"
                            font.bold: true
                            font.pixelSize: 11
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#55FFFFFF"
                }

                ListView {
                    id: locationList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 3
                    model: page.rows

                    delegate: RowLayout {
                        width: locationList.width
                        height: 52
                        spacing: 8

                        Text {
                            Layout.preferredWidth: locationList.width * page.colRatios[0] - 7
                            Layout.minimumWidth: 0
                            text: modelData.building || "—"
                            color: page.editingId === Number(modelData.location_id) ? "#9DE8C2" : "white"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                        }
                        Text {
                            Layout.preferredWidth: locationList.width * page.colRatios[1] - 7
                            Layout.minimumWidth: 0
                            text: modelData.floor || "—"
                            color: "#E3ECF8"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                        }
                        Text {
                            Layout.preferredWidth: locationList.width * page.colRatios[2] - 7
                            Layout.minimumWidth: 0
                            text: modelData.room || "—"
                            color: "#E3ECF8"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                        }
                        Text {
                            Layout.preferredWidth: locationList.width * page.colRatios[3] - 7
                            Layout.minimumWidth: 0
                            text: modelData.asset_categories || "—"
                            color: "#E3ECF8"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 11
                        }
                        Text {
                            Layout.preferredWidth: locationList.width * page.colRatios[4] - 7
                            Layout.minimumWidth: 0
                            text: modelData.asset_info || "No asset assigned"
                            color: "#E3ECF8"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 11
                        }

                        RowLayout {
                            Layout.fillWidth: false
                            Layout.preferredWidth: locationList.width * page.colRatios[5] - 7
                            Layout.minimumWidth: 0
                            spacing: 6

                            GlassButton {
                                label: "Assign"
                                backdropSource: page.backdropSource
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.preferredHeight: 38
                                onClicked: page.openBulk(modelData)
                            }
                            GlassButton {
                                label: "Edit"
                                backdropSource: page.backdropSource
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.preferredHeight: 38
                                onClicked: page.startEdit(modelData)
                            }
                            GlassButton {
                                label: "Delete"
                                backdropSource: page.backdropSource
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.preferredHeight: 38
                                onClicked: {
                                    let result = backend.deleteLocation(modelData.location_id)
                                    if (result.success && page.editingId === Number(modelData.location_id))
                                        page.cancelEdit()
                                    page.success = result.success
                                    page.message = result.message
                                    refresh()
                                }
                            }
                        }
                    }
                }

                Text {
                    visible: page.rows.length === 0
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 12
                    text: "No locations added yet. Use the form above to create one."
                    color: "#DCE8F6"
                    font.pixelSize: 12
                }
            }
        }
    }

    Popup {
        id: bulkPopup
        modal: true
        focus: true
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(720, page.width - 60)
        height: Math.min(580, page.height - 30)
        padding: 20
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        property var selected: ({})
        property int selectedCount: 0
        property var filtered: []
        property string errorMessage: ""

        function targetId() {
            return page.bulkTarget ? Number(page.bulkTarget.location_id) : 0
        }

        function targetLabel() {
            if (!page.bulkTarget) return ""
            var parts = []
            if (page.bulkTarget.building) parts.push(page.bulkTarget.building)
            if (page.bulkTarget.floor) parts.push("Floor " + page.bulkTarget.floor)
            if (page.bulkTarget.room) parts.push("Room " + page.bulkTarget.room)
            return parts.join("  ·  ")
        }

        function isHere(asset) {
            return Number(asset.location_id || 0) === targetId()
        }

        function rebuild() {
            var out = []
            var category = categoryFilter.currentIndex > 0 ? categoryFilter.currentText : ""
            var query = searchBox.text.trim().toLowerCase()
            for (var i = 0; i < page.assets.length; ++i) {
                var asset = page.assets[i]
                if (category !== "" && asset.category !== category) continue
                if (query !== "") {
                    var haystack = (String(asset.asset_code || "") + " " + String(asset.asset_name || "")).toLowerCase()
                    if (haystack.indexOf(query) < 0) continue
                }
                out.push(asset)
            }
            filtered = out
        }

        function setSelected(map) {
            selected = map
            selectedCount = Object.keys(map).length
        }

        function toggle(assetId) {
            var copy = {}
            for (var key in selected) copy[key] = true
            if (copy[assetId]) delete copy[assetId]
            else copy[assetId] = true
            errorMessage = ""
            setSelected(copy)
        }

        function selectAllShown() {
            var copy = {}
            for (var key in selected) copy[key] = true
            for (var i = 0; i < filtered.length; ++i) {
                if (!isHere(filtered[i])) copy[filtered[i].asset_id] = true
            }
            errorMessage = ""
            setSelected(copy)
        }

        function openFor(row) {
            page.bulkTarget = row
            setSelected({})
            errorMessage = ""
            searchBox.text = ""
            categoryFilter.currentIndex = 0
            rebuild()
            open()
        }

        function assign() {
            var ids = []
            for (var key in selected) ids.push(Number(key))
            var result = backend.bulkAssignAssets(targetId(), ids)
            if (result.success) {
                page.success = true
                page.message = result.message
                close()
                page.refresh()
            } else {
                errorMessage = result.message
            }
        }

        background: Rectangle {
            radius: 16
            color: "#172943"
            border.color: "#52708F"
        }

        contentItem: ColumnLayout {
            spacing: 10

            Text {
                text: "Assign assets to location"
                color: "#FFFFFF"
                font.pixelSize: 17
                font.bold: true
                Layout.fillWidth: true
            }
            Text {
                text: bulkPopup.targetLabel()
                color: "#A9DFFF"
                font.pixelSize: 12
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: false
                spacing: 10

                GlassCombo {
                    id: categoryFilter
                    Layout.preferredWidth: 210
                    model: {
                        var values = ["All categories"]
                        var seen = {}
                        for (var i = 0; i < page.assets.length; ++i) {
                            var c = String(page.assets[i].category || "").trim()
                            if (c !== "" && !seen[c]) { seen[c] = true; values.push(c) }
                        }
                        var rest = values.slice(1).sort()
                        return ["All categories"].concat(rest)
                    }
                    onActivated: bulkPopup.rebuild()
                }
                GlassField {
                    id: searchBox
                    Layout.fillWidth: true
                    placeholderText: "Search by code or name"
                    selectByMouse: true
                    onTextChanged: bulkPopup.rebuild()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: false
                spacing: 12

                Text {
                    text: bulkPopup.filtered.length + " shown  ·  " + bulkPopup.selectedCount + " selected"
                    color: "#DCE8F6"
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "Select all shown"
                    color: selectAllMouse.containsMouse ? "#FFFFFF" : "#82C9F5"
                    font.pixelSize: 12
                    font.underline: true
                    MouseArea {
                        id: selectAllMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bulkPopup.selectAllShown()
                    }
                }
                Text {
                    text: "Clear"
                    color: clearMouse.containsMouse ? "#FFFFFF" : "#82C9F5"
                    font.pixelSize: 12
                    font.underline: true
                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bulkPopup.setSelected({})
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 120
                radius: 12
                color: "#0FFFFFFF"
                border.color: "#33FFFFFF"

                ListView {
                    id: bulkList
                    anchors.fill: parent
                    anchors.margins: 6
                    clip: true
                    spacing: 4
                    model: bulkPopup.filtered
                    ScrollBar.vertical: NeonScrollBar { }

                    delegate: Rectangle {
                        width: bulkList.width - 10
                        height: 42
                        radius: 9
                        property bool here: bulkPopup.isHere(modelData)
                        property bool checked: !here && bulkPopup.selected[modelData.asset_id] === true
                        color: checked ? "#4083CFFF" : (rowMouse.containsMouse && !here ? "#22FFFFFF" : "#0DFFFFFF")
                        border.width: 1
                        border.color: checked ? "#9ACFFFFF" : "#22FFFFFF"
                        opacity: here ? 0.5 : 1.0

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10

                            Rectangle {
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                                radius: 5
                                color: checked ? "#82C9F5" : "transparent"
                                border.width: 1
                                border.color: "#AACBEA"
                                Text {
                                    anchors.centerIn: parent
                                    visible: checked || here
                                    text: "✓"
                                    color: checked ? "#10253F" : "#AACBEA"
                                    font.pixelSize: 13
                                    font.bold: true
                                }
                            }
                            Text {
                                Layout.fillWidth: true
                                text: String(modelData.asset_code || "") + "  —  " + String(modelData.asset_name || "")
                                color: "#FFFFFF"
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.preferredWidth: 210
                                horizontalAlignment: Text.AlignRight
                                font.pixelSize: 11
                                color: "#C9D8EA"
                                elide: Text.ElideRight
                                text: here ? "Already here"
                                      : (modelData.building
                                         ? "Now: " + modelData.building + (modelData.room ? ", " + modelData.room : "")
                                         : "Not assigned")
                            }
                        }

                        MouseArea {
                            id: rowMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: here ? Qt.ArrowCursor : Qt.PointingHandCursor
                            enabled: !here
                            onClicked: bulkPopup.toggle(modelData.asset_id)
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: bulkPopup.filtered.length === 0
                        text: "No assets match your filter."
                        color: "#DCE8F6"
                        font.pixelSize: 12
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: bulkPopup.errorMessage !== ""
                text: bulkPopup.errorMessage
                color: "#FFAAAA"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: false
                spacing: 10

                Item { Layout.fillWidth: true }

                Rectangle {
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 38
                    radius: 11
                    color: cancelBulkMouse.containsMouse ? "#33FFFFFF" : "#1AFFFFFF"
                    border.color: "#55FFFFFF"
                    Text { anchors.centerIn: parent; text: "Cancel"; color: "#FFFFFF"; font.pixelSize: 12 }
                    MouseArea {
                        id: cancelBulkMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bulkPopup.close()
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 190
                    Layout.preferredHeight: 38
                    radius: 11
                    enabled: bulkPopup.selectedCount > 0
                    opacity: enabled ? 1.0 : 0.45
                    color: assignMouse.containsMouse && enabled ? "#4C93D6" : "#3A7FC1"
                    Text {
                        anchors.centerIn: parent
                        text: bulkPopup.selectedCount > 0
                              ? "Assign " + bulkPopup.selectedCount + (bulkPopup.selectedCount === 1 ? " asset" : " assets")
                              : "Assign"
                        color: "#FFFFFF"
                        font.pixelSize: 12
                        font.bold: true
                    }
                    MouseArea {
                        id: assignMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bulkPopup.assign()
                    }
                }
            }
        }
    }
}
