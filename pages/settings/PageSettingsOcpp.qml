/*
** Copyright (C) 2026 Victron Energy B.V.
** See LICENSE.txt for license information.
*/

import QtQuick
import Victron.VenusOS

Page {
	id: root

	readonly property string serviceUid: BackendConnection.serviceUidForType("ocppserver")

	VeQuickItem {
		id: serverProductName
		uid: root.serviceUid + "/ProductName"
	}

	VeQItemSortTableModel {
		id: tagModel
		dynamicSortFilter: true
		filterFlags: VeQItemSortTableModel.FilterInvalid
		filterRole: VeQItemTableModel.UniqueIdRole
		// The service names a tag's path in upper case, so this leaves out /IdTags/LastRefused.
		filterRegExp: "/IdTags/[A-Z0-9_]+/IdTag$"
		model: VeQItemTableModel {
			uids: [ root.serviceUid + "/IdTags" ]
			flags: VeQItemTableModel.AddAllChildren | VeQItemTableModel.AddNonLeaves | VeQItemTableModel.DontAddItem
		}
	}

	VeQItemSortTableModel {
		id: chargerModel
		dynamicSortFilter: true
		filterFlags: VeQItemSortTableModel.FilterInvalid
		filterRole: VeQItemTableModel.UniqueIdRole
		filterRegExp: "/Devices/\\w+/Enabled$"
		model: VeQItemTableModel {
			uids: [ root.serviceUid + "/Devices" ]
			flags: VeQItemTableModel.AddAllChildren | VeQItemTableModel.AddNonLeaves | VeQItemTableModel.DontAddItem
		}
	}

	VeQItemSortTableModel {
		id: sortedChargerModel

		filterRole: VeQItemTableModel.ValueRole
		sortColumn: childValues.sortValueColumn
		dynamicSortFilter: true

		model: VeQItemChildModel {
			id: childValues
			model: chargerModel
			sortDelegate: VeQItemSortDelegate {
				id: chargerSortDelegate

				readonly property string chargerUid: buddy.itemParent()?.uid ?? ""

				sortValue: (productNameItem.value || chargePointIdItem.value || "").toUpperCase()

				VeQuickItem {
					id: productNameItem
					uid: chargerSortDelegate.chargerUid + "/ProductName"
				}

				VeQuickItem {
					id: chargePointIdItem
					uid: chargerSortDelegate.chargerUid + "/ChargePointId"
				}
			}
		}
	}

	GradientListView {
		id: chargerListView

		header: SettingsColumn {
			width: parent?.width ?? 0

			ListSwitch {
				//% "Enable OCPP server"
				text: qsTrId("settings_ocpp_enable_server")
				dataItem.uid: Services.settings.serviceUid + "/Settings/Services/Ocpp"
			}

			ListText {
				//% "Server URL"
				text: qsTrId("settings_ocpp_server_url")
				dataItem.uid: root.serviceUid + "/ServerUrl"
				preferredVisible: dataItem.valid
			}

			ListNavigation {
				//% "Charging tags"
				text: qsTrId("settings_ocpp_charging_tags")
				secondaryText: tagModel.rowCount
				preferredVisible: idTagsAdd.valid
				onClicked: Global.pageManager.pushPage("/pages/settings/PageSettingsOcppTags.qml", { title: text, tagModel: tagModel })

				VeQuickItem {
					id: idTagsAdd
					uid: root.serviceUid + "/IdTags/Add"
				}
			}

			ListButton {
				//% "Discover new EV chargers"
				text: qsTrId("settings_ocpp_discover_chargers")
				secondaryText: readOnly
						  //: %1 = number of seconds remaining
						  //% "Active \u2022 %1s remaining"
						? qsTrId("settings_ocpp_discover_active").arg(discoverCountDown.value)
						: CommonWords.start_action
				// Writing 1 during a search doesn't restart it.
				readOnly: discoverCountDown.value > 0
				writeAccessLevel: VenusOS.User_AccessType_User
				preferredVisible: discoverEnable.valid
				onClicked: discoverEnable.setValue(1)

				VeQuickItem {
					id: discoverEnable
					uid: root.serviceUid + "/Discover/Enable"
				}

				VeQuickItem {
					id: discoverCountDown
					uid: root.serviceUid + "/Discover/CountDown"
				}
			}

			SectionHeader {
				//% "EV chargers"
				text: qsTrId("settings_ocpp_ev_chargers")
				preferredVisible: serverProductName.valid
			}

			Label {
				width: parent.width
				topPadding: visible ? Theme.geometry_listItem_height : 0
				//% "No chargers discovered"
				text: qsTrId("settings_ocpp_no_chargers_discovered")
				color: Theme.color_font_secondary
				font.pixelSize: Theme.font_size_body2
				horizontalAlignment: Text.AlignHCenter
				wrapMode: Text.Wrap
				visible: serverProductName.valid && chargerListView.count === 0
			}
		}
		model: sortedChargerModel
		delegate: ListNavigation {
			id: chargerDelegate

			required property VeQItem item
			readonly property string uid: item.itemParent().uid

			text: productName.value || chargePointId.value || ""
			//: Charger status: the user has not allowed this charger to connect
			//% "Not enabled"
			secondaryText: chargerEnabled.value === 0 ? qsTrId("settings_ocpp_charger_not_enabled")
					: chargerConnected.value === 1 ? CommonWords.connected
					: CommonWords.disconnected
			onClicked: Global.pageManager.pushPage("/pages/settings/PageSettingsOcppCharger.qml",
												   { bindPrefix: chargerDelegate.uid, title: text })

			VeQuickItem {
				id: productName
				uid: chargerDelegate.uid + "/ProductName"
			}

			VeQuickItem {
				id: chargePointId
				uid: chargerDelegate.uid + "/ChargePointId"
			}

			VeQuickItem {
				id: chargerEnabled
				uid: chargerDelegate.uid + "/Enabled"
			}

			VeQuickItem {
				id: chargerConnected
				uid: chargerDelegate.uid + "/Connected"
			}
		}
	}
}
