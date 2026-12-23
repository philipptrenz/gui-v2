/*
** Copyright (C) 2026 Victron Energy B.V.
** See LICENSE.txt for license information.
*/

import QtQuick
import Victron.VenusOS

Page {
	id: root

	required property VeQItemSortTableModel tagModel
	readonly property string idTagsUid: BackendConnection.serviceUidForType("ocppserver") + "/IdTags"

	VeQItemSortTableModel {
		id: sortedTagModel

		filterRole: VeQItemTableModel.ValueRole
		sortColumn: childValues.sortValueColumn
		dynamicSortFilter: true

		model: VeQItemChildModel {
			id: childValues
			model: root.tagModel
			sortDelegate: VeQItemSortDelegate {
				sortValue: (nameItem.value || buddy.value || "").toUpperCase()

				VeQuickItem {
					id: nameItem
					uid: (buddy.itemParent()?.uid ?? "") + "/Name"
				}
			}
		}
	}

	VeQuickItem {
		id: idTagsAdd
		uid: root.idTagsUid + "/Add"
	}

	GradientListView {
		id: tagListView

		header: SettingsColumn {
			width: parent?.width ?? 0

			ListButton {
				//% "Add new tag"
				text: qsTrId("settings_ocpp_add_new_tag")
				//% "Add"
				secondaryText: qsTrId("settings_ocpp_add")
				writeAccessLevel: VenusOS.User_AccessType_User
				onClicked: Global.dialogLayer.open(addTagDialogComponent)
			}

			SectionHeader {
				//% "Registered tags"
				text: qsTrId("settings_ocpp_registered_tags")
			}

			Label {
				width: parent.width
				topPadding: visible ? Theme.geometry_listItem_height : 0
				//% "No tags registered"
				text: qsTrId("settings_ocpp_no_tags_registered")
				color: Theme.color_font_secondary
				font.pixelSize: Theme.font_size_body2
				horizontalAlignment: Text.AlignHCenter
				wrapMode: Text.Wrap
				visible: tagListView.count === 0
			}
		}
		model: sortedTagModel
		delegate: ListNavigation {
			id: tagDelegate

			required property VeQItem item
			readonly property string uid: item.itemParent().uid

			text: nameItem.value || item.value || ""
			secondaryText: item.value ?? ""
			onClicked: Global.pageManager.pushPage("/pages/settings/PageSettingsOcppTag.qml",
												   { bindPrefix: tagDelegate.uid, title: text })

			VeQuickItem {
				id: nameItem
				uid: tagDelegate.uid + "/Name"
			}
		}
	}

	Component {
		id: addTagDialogComponent

		ModalDialog {
			id: addTagDialog

			readonly property string tagId: tagIdField.text.trim()
			// Mirrors how the service turns a tag's ID into its path.
			readonly property string tagUid: root.idTagsUid + "/" + tagId.replace(/[^A-Za-z0-9]/g, "_").toUpperCase()
			readonly property string tagIdError: tagId.length === 0
					//% "Enter a tag ID"
					? qsTrId("settings_ocpp_tag_id_empty")
					: registeredTag.valid
					//% "This tag is already registered"
					? qsTrId("settings_ocpp_tag_already_registered")
					: ""
			property bool addTapped
			readonly property bool readByCharger: refusedIdTag.valid && tagId.toUpperCase() === refusedIdTag.value.toUpperCase()
			// deviceForDeviceInstance() is not bindable, so depend on count to re-evaluate
			// when the charger is added to the model.
			readonly property Device refusingCharger: evChargers.count, refusedDeviceInstance.valid
					? evChargers.deviceForDeviceInstance(refusedDeviceInstance.value)
					: null

			function fillInRefusedTag() {
				if (refusedIdTag.valid && ClockTime.clockTime - refusedTime.value < 5 * 60) {
					tagIdField.text = refusedIdTag.value
				}
			}

			//% "Add new tag"
			title: qsTrId("settings_ocpp_add_new_tag")
			//% "Add"
			acceptText: qsTrId("settings_ocpp_add")
			dialogDoneOptions: VenusOS.ModalDialog_DoneOptions_OkAndCancel
			footer.KeyNavigation.up: tagIdField
			focus: true

			tryAccept: function() {
				addTagDialog.addTapped = true
				return addTagDialog.tagIdError.length === 0
			}

			onAccepted: idTagsAdd.setValue(JSON.stringify({ IdTag: addTagDialog.tagId, Name: nameField.text.trim() }))

			// The service refuses a tag whose path another tag has, so this looks up the path, not the ID.
			VeQuickItem {
				id: registeredTag
				uid: addTagDialog.tagId.length > 0 ? addTagDialog.tagUid + "/IdTag" : ""
			}

			contentItem: ModalDialog.FocusableContentItem {
				dialog: addTagDialog

				implicitHeight: contentColumn.implicitHeight

				Column {
					id: contentColumn

					anchors {
						left: parent.left
						leftMargin: Theme.geometry_modalDialog_content_horizontalMargin
						right: parent.right
						rightMargin: Theme.geometry_modalDialog_content_horizontalMargin
					}
					// Half the usual spacing, so that the two-line hint fits above the buttons on a 480 px high screen.
					spacing: Theme.geometry_modalDialog_content_spacing / 2

					Label {
						//% "Name"
						text: qsTrId("settings_ocpp_tag_name")
						color: Theme.color_font_secondary
					}

					TextValidationField {
						id: nameField

						width: parent.width
						focus: true
						horizontalAlignment: Text.AlignLeft
						maximumLength: 32
						KeyNavigation.down: tagIdField
						KeyNavigation.tab: tagIdField
						onAccepted: tagIdField.forceInputFocus()
					}

					Label {
						//% "Tag ID"
						text: qsTrId("settings_ocpp_tag_id")
						color: Theme.color_font_secondary
					}

					TextValidationField {
						id: tagIdField

						width: parent.width
						horizontalAlignment: Text.AlignLeft
						maximumLength: 20
						KeyNavigation.up: nameField
						KeyNavigation.down: addTagDialog.footer
						KeyNavigation.backtab: nameField
					}

					Label {
						readonly property bool showError: addTagDialog.addTapped && addTagDialog.tagIdError.length > 0

						width: parent.width
						font.pixelSize: Theme.font_size_caption
						color: showError ? Theme.color_critical : Theme.color_font_secondary
						wrapMode: Text.Wrap
						text: showError ? addTagDialog.tagIdError
							: addTagDialog.readByCharger
							//: %1 = the charger's name, or "a charger". %2 = when, such as "now", "2m ago" or "Mon 09:06".
							//% "Read by %1 %2"
							? qsTrId("settings_ocpp_tag_read_by")
								//% "a charger"
								.arg(addTagDialog.refusingCharger?.name || qsTrId("settings_ocpp_a_charger"))
								.arg(Utils.formatTimestamp(new Date(refusedTime.value * 1000), ClockTime.dateTime))
							//% "Hold a new tag to a charger with an EV plugged in, or type its ID. Support for tags depends on the charger."
							: qsTrId("settings_ocpp_tag_id_hint")
					}
				}
			}

			// A refused tag changes Time and IdTag in no defined order; the same tag again changes only Time.
			VeQuickItem {
				id: refusedIdTag
				uid: root.idTagsUid + "/LastRefused/IdTag"
				onValueChanged: addTagDialog.fillInRefusedTag()
			}

			VeQuickItem {
				id: refusedTime
				uid: root.idTagsUid + "/LastRefused/Time"
				onValueChanged: addTagDialog.fillInRefusedTag()
			}

			VeQuickItem {
				id: refusedDeviceInstance
				uid: root.idTagsUid + "/LastRefused/DeviceInstance"
			}

			FilteredDeviceModel {
				id: evChargers
				serviceTypes: ["evcharger"]
			}
		}
	}
}
