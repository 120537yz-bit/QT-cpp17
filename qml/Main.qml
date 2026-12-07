
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window

    width: 980
    height: 680
    minimumWidth: 320
    minimumHeight: 480

    visible: true
    title: "DailyKit · 记事本"

    // ==============================
    // 主题设置
    // ==============================

    property bool darkMode: false
    property bool mobileMode: width < 650
    property bool showEditor: false

    property int selectedId: -1
    property string searchText: ""

    property color pageColor: darkMode ? "#171923" : "#F0EFF7"
    property color panelColor: darkMode ? "#222532" : "#F9F8FD"
    property color editorColor: darkMode ? "#252938" : "#FFFFFF"
    property color inputColor: darkMode ? "#191D29" : "#F2F0F8"

    property color ink: darkMode ? "#F0EFF8" : "#302D42"
    property color muted: darkMode ? "#A1A3B5" : "#9290A5"

    property color accent: darkMode ? "#9B8CFF" : "#7668D9"
    property color accentLight: darkMode ? "#37324F" : "#EAE6FA"

    property color borderColor: darkMode ? "#363A4A" : "#E8E5F0"

    property color itemColor: darkMode ? "#292D3B" : "#F5F3FA"
    property color itemHover: darkMode ? "#33374A" : "#EFEDF7"

    property color dangerColor: darkMode ? "#FF858C" : "#D95765"
    property color dangerBg: darkMode ? "#402B35" : "#FFF0F1"

    property color secondaryText: darkMode ? "#85899D" : "#B0B0BF"

    color: pageColor

    Behavior on color {
        ColorAnimation { duration: 200 }
    }

    // ==============================
    // 页面逻辑
    // ==============================

    function clearEditor() {
        selectedId = -1
        titleField.text = ""
        contentField.text = ""

        if (mobileMode)
            showEditor = true
    }

    function openNote(note) {
        selectedId = Number(note.id)
        titleField.text = note.title
        contentField.text = note.content

        if (mobileMode)
            showEditor = true
    }

    function backToList() {
        showEditor = false
        selectedId = -1
        titleField.text = ""
        contentField.text = ""
    }

    function saveCurrentNote() {
        if (selectedId < 0) {
            noteController.addNote(
                titleField.text,
                contentField.text
            )
        } else {
            noteController.updateNote(
                selectedId,
                titleField.text,
                contentField.text
            )
        }

        if (mobileMode)
            backToList()
        else
            clearEditor()
    }

    function containsSearch(note) {
        var key = searchText.trim().toLowerCase()

        if (key.length === 0)
            return true

        return String(note.title).toLowerCase().indexOf(key) >= 0
                || String(note.content).toLowerCase().indexOf(key) >= 0
    }

    // ==============================
    // 顶部导航栏
    // ==============================

    header: ToolBar {
        height: 64

        background: Rectangle {
            color: darkMode ? "#222532" : "#FFFFFF"

            Behavior on color {
                ColorAnimation { duration: 200 }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: mobileMode ? 14 : 24
            anchors.rightMargin: mobileMode ? 14 : 24
            spacing: 11

            Rectangle {
                width: 34
                height: 34
                radius: 11
                color: accent

                Behavior on color {
                    ColorAnimation { duration: 200 }
                }

                Text {
                    anchors.centerIn: parent
                    text: "D"
                    color: "white"
                    font.pixelSize: 20
                    font.bold: true
                }
            }

            Column {
                spacing: 0

                Text {
                    text: "DailyKit"
                    color: ink
                    font.pixelSize: 17
                    font.bold: true
                }

                Text {
                    text: "记录每一个灵感"
                    color: muted
                    font.pixelSize: 10
                }
            }

            Item {
                Layout.fillWidth: true
            }

            // 主题切换按钮

            Button {
                id: themeButton

                implicitWidth: 40
                implicitHeight: 40

                ToolTip.visible: hovered
                ToolTip.text: darkMode ? "切换浅色模式" : "切换深色模式"

                background: Rectangle {
                    radius: 11
                    color: parent.down
                           ? accentLight
                           : parent.hovered
                             ? itemHover
                             : "transparent"

                    Behavior on color {
                        ColorAnimation { duration: 120 }
                    }
                }

                contentItem: Text {
                    text: darkMode ? "☀" : "☾"
                    color: darkMode ? "#FFD479" : accent
                    font.pixelSize: 23
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: darkMode = !darkMode
            }

            // 新建按钮

            Button {
                text: mobileMode ? "＋ 新建" : "＋  新建笔记"

                font.pixelSize: 13
                font.bold: true

                leftPadding: 15
                rightPadding: 15
                topPadding: 9
                bottomPadding: 9

                background: Rectangle {
                    radius: 10

                    color: parent.down
                           ? (darkMode ? "#6558BE" : "#5145C5")
                           : parent.hovered
                             ? (darkMode ? "#8978E8" : "#6558C9")
                             : accent

                    Behavior on color {
                        ColorAnimation { duration: 120 }
                    }
                }

                contentItem: Text {
                    text: parent.text
                    color: "white"
                    font: parent.font
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: clearEditor()
            }
        }
    }

    // ==============================
    // 主体区域
    // ==============================

    RowLayout {
        anchors.fill: parent
        anchors.margins: mobileMode ? 10 : 20
        spacing: mobileMode ? 0 : 18

        // =================================
        // 左侧笔记列表
        // =================================

        Rectangle {
            id: listPanel

            visible: !mobileMode || !showEditor

            Layout.preferredWidth: 310
            Layout.fillWidth: mobileMode
            Layout.fillHeight: true

            radius: 16
            color: panelColor

            border.width: 1
            border.color: borderColor

            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: mobileMode ? 15 : 20
                spacing: 15

                // 标题

                RowLayout {
                    Layout.fillWidth: true

                    Column {
                        spacing: 4

                        Text {
                            text: "我的笔记"
                            color: ink
                            font.pixelSize: 20
                            font.bold: true
                        }

                        Text {
                            text: "整理想法，记录生活"
                            color: muted
                            font.pixelSize: 12
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        radius: 8
                        color: accentLight
                        implicitWidth: countLabel.implicitWidth + 18
                        implicitHeight: 27

                        Text {
                            id: countLabel
                            anchors.centerIn: parent

                            text: noteController.notes.length + " 条"
                            color: accent
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }
                }

                // 搜索框

                Rectangle {
                    Layout.fillWidth: true
                    height: 43

                    radius: 11
                    color: inputColor

                    border.width: searchField.activeFocus ? 1.5 : 1
                    border.color: searchField.activeFocus
                                  ? accent
                                  : borderColor

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 10
                        spacing: 8

                        Text {
                            text: "⌕"
                            color: muted
                            font.pixelSize: 23
                        }

                        TextField {
                            id: searchField

                            Layout.fillWidth: true

                            placeholderText: "搜索笔记..."
                            text: searchText

                            color: ink
                            placeholderTextColor: muted
                            font.pixelSize: 13

                            background: Item {}

                            onTextChanged: searchText = text
                        }

                        ToolButton {
                            visible: searchText.length > 0
                            text: "×"

                            onClicked: {
                                searchText = ""
                                searchField.text = ""
                            }

                            contentItem: Text {
                                text: parent.text
                                color: muted
                                font.pixelSize: 20
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: borderColor
                }

                // 笔记列表

                ListView {
                    id: noteList

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    clip: true
                    spacing: 9

                    model: noteController.notes

                    ScrollBar.vertical: ScrollBar {
                        id: noteScrollBar

                        active: hovered || pressed
                        policy: ScrollBar.AsNeeded

                        width: 4
                        hoverEnabled: true

                        background: Rectangle {
                            color: "transparent"
                        }

                        contentItem: Rectangle {
                            implicitWidth: 4
                            radius: 2

                            color: noteScrollBar.pressed
                                   ? accent
                                   : noteScrollBar.hovered
                                     ? accent
                                     : (darkMode ? "#55596D" : "#C9C5D8")

                            opacity: noteScrollBar.active ? 0.9 : 0.45

                            Behavior on opacity {
                                NumberAnimation { duration: 150 }
                            }
                        }
                    }

                    property bool hasVisibleNotes: {
                        for (var i = 0; i < noteController.notes.length; i++) {
                            if (window.containsSearch(noteController.notes[i]))
                                return true
                        }
                        return false
                    }

                    delegate: Rectangle {
                        id: noteItem

                        required property var modelData

                        property bool selected:
                            Number(modelData.id) === selectedId

                        property bool matched:
                            window.containsSearch(modelData)

                        width: noteList.width
                        height: 91

                        visible: matched

                        radius: 12

                        color: selected
                               ? accentLight
                               : mouseArea.containsMouse
                                 ? itemHover
                                 : itemColor

                        border.width: selected ? 1 : 0
                        border.color: selected ? accent : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }

                        Column {
                            anchors.fill: parent
                            anchors.margins: 13
                            spacing: 7

                            Row {
                                width: parent.width
                                spacing: 6

                                Rectangle {
                                    width: 4
                                    height: 15
                                    radius: 2
                                    color: selected ? accent : borderColor
                                }

                                Text {
                                    width: parent.width - 15

                                    text: modelData.title || "无标题笔记"

                                    color: ink
                                    font.pixelSize: 14
                                    font.bold: true

                                    elide: Text.ElideRight
                                }
                            }

                            Text {
                                width: parent.width

                                text: modelData.content.replace(/\n/g, " ")
                                color: muted
                                font.pixelSize: 12

                                elide: Text.ElideRight
                                maximumLineCount: 1
                            }

                            Text {
                                width: parent.width

                                text: modelData.updatedAt
                                color: secondaryText
                                font.pixelSize: 10

                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: mouseArea

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: openNote(modelData)
                        }
                    }

                    // 空列表状态

                    Column {
                        anchors.centerIn: parent
                        spacing: 10

                        visible: noteController.notes.length === 0

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "✎"
                            color: accent
                            font.pixelSize: 43
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "还没有笔记"
                            color: ink
                            font.pixelSize: 15
                            font.bold: true
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "点击右上角，创建第一条笔记"
                            color: muted
                            font.pixelSize: 11
                        }
                    }

                    // 搜索无结果

                    Column {
                        anchors.centerIn: parent
                        spacing: 7

                        visible: noteController.notes.length > 0
                                 && searchText.trim().length > 0
                                 && !noteList.hasVisibleNotes

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "没有找到相关笔记"
                            color: muted
                            font.pixelSize: 13
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: borderColor
                }

                // 数据库状态

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 7

                    Rectangle {
                        width: 7
                        height: 7
                        radius: 4
                        color: "#39B980"
                    }

                    Text {
                        Layout.fillWidth: true

                        text: noteController.statusText

                        color: muted
                        font.pixelSize: 10

                        elide: Text.ElideRight
                    }
                }
            }
        }

        // =================================
        // 右侧编辑区域
        // =================================

        Rectangle {
            id: editorPanel

            visible: !mobileMode || showEditor

            Layout.fillWidth: true
            Layout.fillHeight: true

            radius: 16
            color: editorColor

            border.width: 1
            border.color: borderColor

            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: mobileMode ? 15 : 25
                spacing: 17

                // 编辑器顶部

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 9

                    Button {
                        visible: mobileMode

                        text: "‹"
                        font.pixelSize: 25

                        implicitWidth: 38
                        implicitHeight: 38

                        background: Rectangle {
                            radius: 10
                            color: parent.down ? accentLight : inputColor
                        }

                        contentItem: Text {
                            text: parent.text
                            color: ink
                            font: parent.font
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: backToList()
                    }

                    Column {
                        spacing: 4

                        Text {
                            text: selectedId < 0
                                  ? "新建笔记"
                                  : "编辑笔记"

                            color: ink
                            font.pixelSize: 20
                            font.bold: true
                        }

                        Text {
                            text: selectedId < 0
                                  ? "记录此刻的想法"
                                  : "继续完善你的笔记"

                            color: muted
                            font.pixelSize: 11
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // 删除当前正在编辑的笔记

                    Button {
                        visible: selectedId > 0

                        text: "删除"
                        font.pixelSize: 12

                        leftPadding: 13
                        rightPadding: 13

                        background: Rectangle {
                            radius: 9
                            color: parent.down ? accentLight : dangerBg
                        }

                        contentItem: Text {
                            text: parent.text
                            color: dangerColor
                            font: parent.font
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            deleteDialog.deleteNoteId = selectedId
                            deleteDialog.open()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: borderColor
                }

                // 标题输入

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 7

                    Text {
                        text: "标题"
                        color: muted
                        font.pixelSize: 12
                        font.bold: true
                    }

                    TextField {
                        id: titleField

                        Layout.fillWidth: true
                        implicitHeight: 53

                        placeholderText: titleField.text === ""
                                         ? "给这条笔记起个标题..."
                                         : ""

                        color: ink
                        font.pixelSize: 14

                        verticalAlignment: TextInput.AlignVCenter
                        placeholderTextColor: muted

                        leftPadding: 15
                        rightPadding: 15

                        background: Rectangle {
                            radius: 11
                            color: inputColor

                            border.width: titleField.activeFocus ? 1.5 : 1
                            border.color: titleField.activeFocus
                                          ? accent
                                          : borderColor
                        }
                    }
                }

                // 正文编辑区

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "正文内容"
                            color: muted
                            font.pixelSize: 12
                            font.bold: true
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        Text {
                            text: contentField.text.length + " 字符"
                            color: muted
                            font.pixelSize: 10
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        radius: 11
                        color: inputColor

                        border.width: contentField.activeFocus ? 1.5 : 1
                        border.color: contentField.activeFocus
                                      ? accent
                                      : borderColor

                        Behavior on color {
                            ColorAnimation { duration: 200 }
                        }

                        TextArea {
                            id: contentField

                            anchors.fill: parent
                            anchors.leftMargin: 15
                            anchors.rightMargin: 15
                            anchors.topMargin: 20
                            anchors.bottomMargin: 12

                            placeholderText: contentField.text === ""
                                             ? "在这里写下你的想法、灵感和计划..."
                                             : ""

                            color: ink
                            placeholderTextColor: muted

                            font.pixelSize: 14

                            wrapMode: TextArea.Wrap
                            selectByMouse: true

                            padding: 2

                            background: Item {}
                        }
                    }
                }

                // 底部操作栏

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Column {
                        visible: !mobileMode
                        spacing: 3

                        Text {
                            text: "DailyKit"
                            color: accent
                            font.pixelSize: 11
                            font.bold: true
                        }

                        Text {
                            text: "内容保存在本机 SQLite 数据库"
                            color: muted
                            font.pixelSize: 10
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Button {
                        text: "保存笔记"

                        implicitHeight: 44
                        implicitWidth: mobileMode ? 120 : 145

                        font.pixelSize: 13
                        font.bold: true

                        background: Rectangle {
                            radius: 11

                            color: parent.down
                                   ? (darkMode ? "#6558BE" : "#5145C5")
                                   : parent.hovered
                                     ? (darkMode ? "#8978E8" : "#6558C9")
                                     : accent

                            Behavior on color {
                                ColorAnimation { duration: 120 }
                            }
                        }

                        contentItem: Text {
                            text: parent.text

                            color: "white"
                            font: parent.font

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: saveCurrentNote()
                    }
                }
            }
        }
    }

    // ==============================
    // 删除确认对话框
    // ==============================

    Dialog {
        id: deleteDialog

        property int deleteNoteId: -1

        anchors.centerIn: parent

        width: Math.min(window.width - 48, 340)

        modal: true
        focus: true
        padding: 20

        closePolicy: Popup.CloseOnEscape

        background: Rectangle {
            color: darkMode ? "#242735" : "#FFFFFF"
            radius: 20
            border.width: 1
            border.color: darkMode ? "#35394B" : "#E9EAF0"
        }

        contentItem: ColumnLayout {
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    width: 44
                    height: 44
                    radius: 14
                    color: darkMode ? "#402B35" : "#FFF0F0"

                    Label {
                        anchors.centerIn: parent
                        text: "⌫"
                        font.pixelSize: 24
                        color: "#E05252"
                    }
                }

                Label {
                    Layout.fillWidth: true

                    text: "删除这条笔记？"
                    font.pixelSize: 19
                    font.bold: true
                    color: ink
                }
            }

            Label {
                Layout.fillWidth: true

                text: "删除后将无法恢复，确定要删除这条笔记吗？"
                font.pixelSize: 14
                color: muted
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    text: "取消"

                    Layout.fillWidth: true
                    Layout.preferredHeight: 42

                    background: Rectangle {
                        radius: 11
                        color: darkMode ? "#35394B" : "#F0F1F5"
                    }

                    contentItem: Label {
                        text: "取消"
                        color: ink
                        font.pixelSize: 14

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: deleteDialog.close()
                }

                Button {
                    text: "确认删除"

                    Layout.fillWidth: true
                    Layout.preferredHeight: 42

                    background: Rectangle {
                        radius: 11
                        color: "#E05252"
                    }

                    contentItem: Label {
                        text: "确认删除"
                        color: "white"
                        font.pixelSize: 14
                        font.bold: true

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        noteController.deleteNote(deleteDialog.deleteNoteId)

                        deleteDialog.close()

                        selectedId = -1
                        titleField.text = ""
                        contentField.text = ""

                        if (mobileMode)
                            showEditor = false
                    }
                }
            }
        }
    }
}
