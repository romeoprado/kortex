import QtQuick
import QtQuick.Layouts
import qs.services
import qs.widgets

// Clima, com o ícone e a temperatura atual. O clique abre o tempo agora (temperatura e descrição;
// ao lado, sensação, umidade e vento) e a previsão de 7 dias. O botão Cidade, no pé do painel, abre
// a janela de digitar o local (modules/weather/CityPrompt.qml).
BarButton {
    id: root
    required property string screenName

    icon: Weather.ready ? Weather.icon : (Weather.loading ? "" : Icons.cloud)
    label: Weather.ready ? Weather.temp + "°" : (Weather.loading ? "…" : "")
    active: popup.visible
    onClicked: Popups.toggle("weather", screenName)

    BarPopup {
        id: popup
        target: root
        popupId: "weather"
        screenName: root.screenName
        panelWidth: 450

        PopupTitle {
            text: Weather.location || "Clima"
            icon: Icons.location
            PlainButton {
                icon: Icons.refresh
                implicitWidth: 32
                implicitHeight: 28
                onClicked: Weather.refresh()
            }
        }

        // carregando pela primeira vez: o desenho do painel em blocos que respiram em onda
        ColumnLayout {
            visible: !Weather.ready && Weather.loading
            Layout.fillWidth: true
            spacing: 12

            // os dois cartões do tempo agora, meio a meio
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Skeleton { Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 76; delay: 120 }
                Skeleton { Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 76; delay: 240 }
            }

            Repeater {
                model: 4
                Skeleton {
                    required property int index
                    Layout.fillWidth: true
                    implicitHeight: 26
                    delay: 480 + index * 120
                }
            }
        }

        // Tempo agora em dois cartões meio a meio, da mesma altura: à esquerda o ícone, a temperatura
        // e a descrição; à direita sensação, umidade e vento
        RowLayout {
            visible: Weather.ready
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1   // metade da linha
                implicitHeight: now.implicitHeight + 18
                radius: Theme.radiusSmall
                color: Theme.bgAlt

                RowLayout {
                    id: now
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12

                    Icon {
                        text: Weather.icon
                        color: Theme.accent
                        size: 40
                    }
                    // uma descrição longa encolhe com "…"
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Text {
                            text: Weather.temp + "°C"
                            color: Theme.fgBright
                            font.family: Theme.font
                            font.pixelSize: Theme.textTitle + 6   // 24 no tamanho padrão; acompanha o tamanho do texto
                            font.bold: true
                        }
                        Text {
                            Layout.fillWidth: true
                            text: Weather.desc
                            color: Theme.fg
                            font.family: Theme.font
                            font.pixelSize: Theme.textBody
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1   // metade da linha
                implicitHeight: stats.implicitHeight + 18
                radius: Theme.radiusSmall
                color: Theme.bgAlt

                // ícone, nome e o valor encostado à direita
                ColumnLayout {
                    id: stats
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5

                    Repeater {
                        model: [
                            { icon: Icons.feelsLike, k: "Sensação", v: Weather.feels + "°" },
                            { icon: Icons.humidity, k: "Umidade", v: Weather.humidity + "%" },
                            { icon: Icons.wind, k: "Vento", v: Weather.wind + " km/h" }
                        ]
                        RowLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 8
                            Icon {
                                text: modelData.icon
                                color: Theme.accent
                                size: Theme.fontSize + 1
                            }
                            Text {
                                Layout.fillWidth: true
                                text: modelData.k
                                color: Theme.fgDim
                                font.family: Theme.font
                                font.pixelSize: Theme.textSmall
                                elide: Text.ElideRight
                            }
                            Text {
                                text: modelData.v
                                color: Theme.fgBright
                                font.family: Theme.font
                                font.pixelSize: Theme.textSmall
                                font.bold: true
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            visible: Weather.days.length > 0
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.muted
        }

        // Um dia por linha: com 7 dias, colunas lado a lado ficam apertadas demais
        ColumnLayout {
            visible: Weather.days.length > 0
            Layout.fillWidth: true
            spacing: 2

            Repeater {
                model: Weather.days
                Rectangle {
                    id: dayRow
                    required property var modelData
                    required property int index
                    readonly property date day: new Date(modelData.date + "T12:00:00")

                    Layout.fillWidth: true
                    implicitHeight: 34
                    radius: Theme.radiusSmall
                    color: index === 0 ? Theme.bgAlt : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 12

                        Text {
                            Layout.preferredWidth: 64
                            text: dayRow.index === 0 ? "Hoje"
                                : dayRow.day.toLocaleDateString(Qt.locale(), "ddd").replace(/\.$/, "") + " " + dayRow.day.getDate()
                            color: dayRow.index === 0 ? Theme.fgBright : Theme.fg
                            font.family: Theme.font
                            font.pixelSize: Theme.textBody
                            font.bold: dayRow.index === 0
                        }
                        Icon {
                            Layout.preferredWidth: 22
                            text: dayRow.modelData.icon
                            color: Theme.accent
                            size: 22
                        }
                        Text {
                            Layout.fillWidth: true
                            text: dayRow.modelData.text
                            color: Theme.fgDim
                            font.family: Theme.font
                            font.pixelSize: Theme.textSmall
                            elide: Text.ElideRight
                        }
                        Row {
                            Layout.preferredWidth: 58
                            layoutDirection: Qt.RightToLeft   // encosta à direita, como o texto que havia
                            spacing: 2
                            // Largura fixa (a de "100%"): o ícone de chuva fica na mesma coluna em todas as linhas
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: rainWidth.advanceWidth
                                horizontalAlignment: Text.AlignRight
                                text: dayRow.modelData.rain + "%"
                                color: Theme.fgDim
                                font.family: Theme.font
                                font.pixelSize: Theme.textSmall
                                TextMetrics { id: rainWidth; font.family: Theme.font; font.pixelSize: Theme.textSmall; text: "100%" }
                            }
                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Icons.rainChance
                                color: Theme.fgDim
                                size: Theme.fontSize + 1
                            }
                        }
                        Text {
                            Layout.preferredWidth: 36
                            horizontalAlignment: Text.AlignRight
                            text: dayRow.modelData.min + "°"
                            color: Theme.fgDim
                            font.family: Theme.font
                            font.pixelSize: Theme.textBody
                        }
                        Text {
                            Layout.preferredWidth: 36
                            horizontalAlignment: Text.AlignRight
                            text: dayRow.modelData.max + "°"
                            color: Theme.fgBright
                            font.family: Theme.font
                            font.pixelSize: Theme.textBody
                            font.bold: true
                        }
                    }
                }
            }
        }

        Text {
            visible: Weather.error !== ""
            Layout.fillWidth: true
            // com nova tentativa marcada, diz quando
            text: Weather.error + (Weather.retryAt
                ? " · nova tentativa às " + Weather.retryAt.toLocaleTimeString(Qt.locale(), Settings.data.use24h ? "HH:mm" : "h:mm AP")
                : "")
            color: Theme.red
            font.family: Theme.font
            font.pixelSize: Theme.textSmall
            wrapMode: Text.Wrap
        }

        // Popups da barra não recebem teclado: digitar a cidade abre uma janela própria
        PlainButton {
            Layout.fillWidth: true
            alignLeft: true
            icon: Icons.location
            text: "Cidade: " + (Settings.data.weatherCity.trim() || "automática")
            onClicked: Popups.openCityPrompt()
        }
    }
}
