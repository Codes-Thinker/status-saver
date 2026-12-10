import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/services/status_permission_service.dart';
import 'package:watsapp_status_sever/widgets/status_permission_dialog.dart';

void main() {
  testWidgets('cancel leaves the current screen without requesting access', (
    tester,
  ) async {
    final permissionService = _FakeStatusPermissionService();
    final harnessKey = GlobalKey<_PermissionFlowHarnessState>();

    await tester.pumpWidget(
      MaterialApp(
        home: _PermissionFlowHarness(
          key: harnessKey,
          permissionService: permissionService,
        ),
      ),
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('Grant Permission'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(permissionService.requestCount, 0);
    expect(harnessKey.currentState!.result, StatusAccess.denied);
  });

  testWidgets('granted access returns to the pending action', (tester) async {
    final permissionService = _FakeStatusPermissionService(
      requestResult: StatusAccess.granted,
    );
    final harnessKey = GlobalKey<_PermissionFlowHarnessState>();

    await tester.pumpWidget(
      MaterialApp(
        home: _PermissionFlowHarness(
          key: harnessKey,
          permissionService: permissionService,
        ),
      ),
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grant Permission'));
    await tester.pumpAndSettle();

    expect(permissionService.requestCount, 1);
    expect(harnessKey.currentState!.result, StatusAccess.granted);
  });

  testWidgets('permanently denied access offers settings then rechecks', (
    tester,
  ) async {
    final permissionService = _FakeStatusPermissionService(
      initialAccess: StatusAccess.permanentlyDenied,
      accessAfterSettings: StatusAccess.granted,
      onOpenSettings: () {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
      },
    );
    final harnessKey = GlobalKey<_PermissionFlowHarnessState>();

    await tester.pumpWidget(
      MaterialApp(
        home: _PermissionFlowHarness(
          key: harnessKey,
          permissionService: permissionService,
        ),
      ),
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('Open Settings'), findsOneWidget);
    await tester.tap(find.text('Open Settings'));
    await tester.pumpAndSettle();

    expect(permissionService.settingsCount, 1);
    expect(harnessKey.currentState!.result, StatusAccess.granted);
  });
}

class _PermissionFlowHarness extends StatefulWidget {
  final StatusPermissionService permissionService;

  const _PermissionFlowHarness({super.key, required this.permissionService});

  @override
  State<_PermissionFlowHarness> createState() => _PermissionFlowHarnessState();
}

class _PermissionFlowHarnessState extends State<_PermissionFlowHarness> {
  StatusAccess? result;

  Future<void> _start() async {
    final access = await requestStatusFolderAccess(
      context,
      permissionService: widget.permissionService,
      promptKind: StatusPermissionPromptKind.postToStatus,
    );
    if (mounted) setState(() => result = access);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        TextButton(onPressed: _start, child: const Text('Start')),
        Text('Result: $result'),
      ],
    ),
  );
}

class _FakeStatusPermissionService extends StatusPermissionService {
  final StatusAccess initialAccess;
  final StatusAccess requestResult;
  final StatusAccess accessAfterSettings;
  final VoidCallback? onOpenSettings;

  _FakeStatusPermissionService({
    this.initialAccess = StatusAccess.denied,
    this.requestResult = StatusAccess.denied,
    this.accessAfterSettings = StatusAccess.denied,
    this.onOpenSettings,
  }) : _access = initialAccess;

  StatusAccess _access;
  int requestCount = 0;
  int settingsCount = 0;

  @override
  Future<StatusAccess> checkAccess() async => _access;

  @override
  Future<StatusAccess> requestAccess() async {
    requestCount++;
    _access = requestResult;
    return _access;
  }

  @override
  Future<bool> openPermissionSettings() async {
    settingsCount++;
    onOpenSettings?.call();
    _access = accessAfterSettings;
    return true;
  }
}
