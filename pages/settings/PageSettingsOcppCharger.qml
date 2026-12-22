/*
** Copyright (C) 2026 Victron Energy B.V.
** See LICENSE.txt for license information.
*/

import QtQuick
import Victron.VenusOS

Page {
	id: root

	required property string bindPrefix

	GradientListView {
		model: ListItemComponentModel {
			ListItemComponent {
				ListSwitch {
					text: CommonWords.enabled
					dataItem.uid: root.bindPrefix + "/Enabled"
					writeAccessLevel: VenusOS.User_AccessType_User
				}
			}

			ListItemComponent {
				ListText {
					text: CommonWords.status
					dataItem.uid: root.bindPrefix + "/Connected"
					secondaryText: dataItem.value === 1 ? CommonWords.connected : CommonWords.disconnected
				}
			}

			ListItemComponent {
				dataItem: VeQuickItem { uid: root.bindPrefix + "/ProductName" }
				preferredVisible: dataItem.valid

				ListText {
					//% "Product"
					text: qsTrId("settings_ocpp_charger_product")
					dataItem: listItemComponent.dataItem
				}
			}

			ListItemComponent {
				ListText {
					//% "Charge point ID"
					text: qsTrId("settings_ocpp_charger_charge_point_id")
					dataItem.uid: root.bindPrefix + "/ChargePointId"
				}
			}

			ListItemComponent {
				showAccessLevel: VenusOS.User_AccessType_Installer

				ListText {
					text: CommonWords.ip_address
					dataItem.uid: root.bindPrefix + "/Address"
				}
			}
		}
	}
}
