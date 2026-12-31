# ADR-0014 Office member profile photos

Staff can attach, replace or remove an optional profile photo through the existing member save. The browser decodes JPEG, PNG or WebP files up to 10 MB and redraws them as a small JPEG, up to 160 pixels on the longest side. It saves only the thumbnail, with no original file or metadata. The photo is a display asset for the staff directory and form. It is not used by attendance or face recognition.

The authenticated office workspace stores the optional `profilePhoto` as a bounded JPEG data URL in the member record. The revision check and existing backup limit still apply to the whole workspace. Older version 4 backups can omit the field. New backups contain the photos along with the member records, so the same access and retention controls apply. Removing a photo from the current workspace does not remove it from existing exported backups. Kiosk responses and aggregate attendance reports do not include the field.

Rollback restores the former UI without needing a database migration. Older code preserves the field during member edits and version 4 backup operations. Staff should use the new edit form to remove a photo before rollback if removal is needed.
