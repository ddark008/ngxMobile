import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:ngx_mobile/data/api/paperless_api.dart';
import 'package:ngx_mobile/data/db/app_database.dart';
import 'package:ngx_mobile/data/repositories/file_store.dart';
import 'package:ngx_mobile/domain/models/server.dart';
import 'package:ngx_mobile/services/profile_session.dart';

import 'mock_paperless.dart';

AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// A mock server populated with realistic sample data.
class SampleData {
  SampleData(this.mock) {
    inbox = mock.addLabel('tags', 'Inbox', color: '#1e88e5', inbox: true);
    invoice = mock.addLabel('tags', 'Invoice', color: '#e53935');
    tax = mock.addLabel('tags', 'Tax 2026', color: '#43a047');
    utility = mock.addLabel('correspondents', 'City Utilities');
    insurer = mock.addLabel('correspondents', 'Northern Insurance');
    invoiceType = mock.addLabel('document_types', 'Invoice');
    finance = mock.addLabel('storage_paths', 'Finance');
    electricity = mock.addDocument(
      title: 'Electricity bill October',
      content: 'City Utilities invoice 248 kWh total 90.28 EUR',
      created: '2026-11-03',
      correspondent: utility,
      documentType: invoiceType,
      tags: [inbox, invoice],
    );
    policy = mock.addDocument(
      title: 'Car insurance 2027',
      content: 'Northern Insurance policy premium 412.60 EUR',
      created: '2026-11-12',
      correspondent: insurer,
      tags: [inbox],
    );
    taxNotice = mock.addDocument(
      title: 'Tax assessment 2025',
      content: 'Refund 642.17 EUR',
      created: '2026-09-18',
      storagePath: finance,
      tags: [tax],
    );
  }

  final MockPaperless mock;
  late final int inbox, invoice, tax, utility, insurer, invoiceType, finance;
  late final int electricity, policy, taxNotice;
}

const testProfile = ServerProfile(id: 1, name: 'Test', baseUrl: 'http://mock.local', apiVersion: 10, username: 'admin');

PaperlessApi mockApi(MockPaperless mock, {int apiVersion = 10}) => PaperlessApi(
  baseUrl: testProfile.baseUrl,
  token: mock.token,
  apiVersion: apiVersion,
  adapter: MockPaperlessAdapter(mock),
);

Future<ProfileSession> mockSession(MockPaperless mock, AppDatabase db, {Directory? dir}) async {
  final root = dir ?? await Directory.systemTemp.createTemp('ngx_test');
  await db
      .into(db.serverProfiles)
      .insertOnConflictUpdate(ServerProfilesCompanion.insert(name: testProfile.name, baseUrl: testProfile.baseUrl));
  return ProfileSession.create(
    db: db,
    profile: testProfile,
    token: mock.token,
    files: FileStore(db: db, rootDir: root, databasePath: null),
    storageDir: root,
    api: mockApi(mock),
  );
}

/// Custom fields with values on the sample documents.
class CustomFieldSample {
  CustomFieldSample(this.mock, this.data) {
    amount = mock.addCustomField('Amount', 'monetary', extra: {'default_currency': 'EUR'});
    status = mock.addCustomField(
      'Status',
      'select',
      extra: {
        'select_options': [
          {'id': 'opt-open', 'label': 'Open'},
          {'id': 'opt-paid', 'label': 'Paid'},
        ],
      },
    );
    due = mock.addCustomField('Due', 'date');
    paid = mock.addCustomField('Paid', 'boolean');
    contract = mock.addCustomField('Contract no', 'string');
    related = mock.addCustomField('Related', 'documentlink');
    mock.serverEdit(data.electricity, {
      'custom_fields': [
        {'field': amount, 'value': 'EUR90.28'},
        {'field': status, 'value': 'opt-open'},
        {'field': due, 'value': '2026-12-01'},
        {'field': paid, 'value': false},
      ],
    });
    mock.serverEdit(data.policy, {
      'custom_fields': [
        {'field': amount, 'value': 'EUR412.60'},
        {'field': status, 'value': 'opt-paid'},
        {'field': contract, 'value': 'NI-2027-554'},
        {
          'field': related,
          'value': [data.electricity],
        },
      ],
    });
  }

  final MockPaperless mock;
  final SampleData data;
  late final int amount, status, due, paid, contract, related;
}
