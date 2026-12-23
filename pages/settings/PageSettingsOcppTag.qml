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
				ListTextField {
					//% "Name"
					text: qsTrId("settings_ocpp_tag_name")
					dataItem.uid: root.bindPrefix + "/Name"
					maximumLength: 32
					writeAccessLevel: VenusOS.User_AccessType_User
				}
			}

			ListItemComponent {
				ListText {
					//% "Tag ID"
					text: qsTrId("settings_ocpp_tag_id")
					dataItem.uid: root.bindPrefix + "/IdTag"
				}
			}

			ListItemComponent {
				SectionHeader {}
			}

			ListItemComponent {
				ListButton {
					//% "Remove tag"
					text: qsTrId("settings_ocpp_remove_tag")
					secondaryText: CommonWords.remove
					writeAccessLevel: VenusOS.User_AccessType_User
					buttonBorderColor: Theme.color_critical
					buttonBackgroundColor: Theme.color_darkCritical
					buttonColor: Theme.color_darkCritical_text
					onClicked: Global.dialogLayer.open(removeTagDialog)
				}
			}
		}
	}

	Component {
		id: removeTagDialog

		ModalWarningDialog {
			//% "Remove tag?"
			title: qsTrId("settings_ocpp_remove_tag_title")
			dialogDoneOptions: VenusOS.ModalDialog_DoneOptions_OkAndCancel
			acceptText: CommonWords.remove
			onAccepted: {
				removeTag.setValue(1)
				Global.pageManager.popPage()
			}

			VeQuickItem {
				id: removeTag
				uid: root.bindPrefix + "/Remove"
			}
		}
	}
}
