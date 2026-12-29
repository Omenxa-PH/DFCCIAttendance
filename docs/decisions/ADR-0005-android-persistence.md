# ADR-0005 · Android encrypted persistence

**Phase 03 implementation · 28 December 2026 · S13, S20**

Use Drift and sqlite3 with the upstream SQLite3MultipleCiphers build hook. Select its ChaCha20 cipher explicitly and check that it reports that cipher before reading the database. Protect a randomly generated database secret using Flutter Secure Storage backed by Android Keystore. Use full SQLite synchronization for durable commits. Fail storage initialization on an unavailable key, unreadable database or unsupported schema. Do not delete the existing data or regenerate a missing key when any database file exists.

The app uses a private file and declares backup and transfer exclusions. Managed synchronized data, recovery archives and key rotation follow their approved phase gates. Keep existing keys and files together on update. For a future production downgrade, prepare a compatible forward repair or approved restore before modifying the only register.

[Drift encryption guidance](https://drift.simonbinder.eu/platforms/encryption/) describes encrypted native hooks. [SQLite3MultipleCiphers](https://github.com/utelle/SQLite3MultipleCiphers/blob/main/LICENSE) publishes its MIT license. [Flutter Secure Storage](https://pub.dev/packages/flutter_secure_storage) provides the platform adapter. SQLCipher packaging remains a possible future decision if requirements change. The tested Flutter, Android and dependency versions belong in the build and evidence records. Device behavior remains subject to qualification.
