# ADR-0013 Web kiosk name results

The requester asked for complete matched names in the public web kiosk search. During an assigned open service, a query of at least three characters searches name fragments and shows full matching names, ten per page. Identical names appear without a selectable check-in and direct the user to QR or a volunteer. Other results use opaque, expiring, service-bound selection references and require explicit confirmation. Blank searches do not return records. Search responses disclose matched names to unsigned visitors during the open service, so release review must consider that exposure under S07/T07.

The web suggestions request accepts an optional zero-based page. Its existing suggestions array remains, with an added hasMore flag. Clients that omit the page receive the first page. Mobile contracts and persisted data do not change. Rolling back the web application restores masked prefix suggestions without a data migration.
