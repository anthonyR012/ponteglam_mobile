import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:ponte_glam/config/constant/enum_constant.dart';
import 'package:ponte_glam/config/constant/keys_constant.dart';
import 'package:ponte_glam/config/utils/session_mode_util.dart';
import 'package:ponte_glam/src/shared/roles/data/model/user_roles_model.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;

void main() {
  setUpAll(tz.initializeTimeZones);

  group('UserRolesModel', () {
    test('parses owner and worker profiles', () {
      final roles = UserRolesModel.fromJson({
        'is_owner': true,
        'owned_headquarters': [
          {'id': 1, 'name': 'Sede', 'company_id': 2, 'company_name': 'Empresa'}
        ],
        'worker_profiles': [
          {
            'worker_id': 7,
            'headquarter_id': 1,
            'headquarter_name': 'Sede',
            'company_id': 2,
            'company_name': 'Empresa'
          }
        ],
      });

      expect(roles.isOwner, isTrue);
      expect(roles.isWorker, isTrue);
      expect(roles.ownedHeadquarters.single.companyName, 'Empresa');
      expect(roles.workerProfileFor(1)?.workerId, 7);
      expect(roles.workerProfileFor(99), isNull);
    });

    test('tolerates a response without role fields', () {
      final roles = UserRolesModel.fromJson(const {});
      expect(roles.isOwner, isFalse);
      expect(roles.isWorker, isFalse);
    });

    test('survives a toJson/fromJson round trip', () {
      const roles = UserRolesModel(
        isOwner: true,
        workerProfiles: [
          WorkerProfileModel(
              workerId: 1,
              headquarterId: 2,
              headquarterName: 'S',
              companyId: 3,
              companyName: 'E')
        ],
      );
      expect(UserRolesModel.fromJson(roles.toJson()), roles);
    });
  });

  group('MyAppointmentModel', () {
    test('parses the my-appointments payload', () {
      final appointment = MyAppointmentModel.fromJson({
        'id': 10,
        'appointment_id': 5,
        'service_name': 'Corte',
        'start_time': '2026-12-20T15:00:00+0000',
        'end_time': '2026-12-20T16:00:00+0000',
        'status': 'pending',
        'status_description': 'Pendiente por confirmar',
        'payment_method': 'cash',
        'cash_payment_registered': false,
        'can_confirm_cash': true,
        'can_cancel': true,
        'client_name': 'Ana',
        'addons': [],
        'is_home_service': false,
        'home_address': null,
        'cancelled_by': null,
        'cancelled_by_name': null,
        'cancellation_reason': null,
      });

      expect(appointment.appointmentId, 5);
      expect(appointment.isCash, isTrue);
      expect(appointment.canConfirmCash, isTrue);
      expect(appointment.startTime, isNotNull);
      expect(appointment.homeAddress, isNull);
    });

    test('keeps cancellation data', () {
      final appointment = MyAppointmentModel.fromJson({
        'id': 1,
        'appointment_id': 1,
        'service_name': 'Tinte',
        'status': 'cancelled',
        'cancelled_by': 'supplier',
        'cancelled_by_name': 'Proveedor',
        'cancellation_reason': 'Imprevisto',
      });
      expect(appointment.isCancelled, isTrue);
      expect(appointment.cancelledByName, 'Proveedor');
      expect(appointment.cancellationReason, 'Imprevisto');
    });
  });

  group('SessionModeStore', () {
    Future<void> useStore(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      final prefs = await SharedPreferences.getInstance();
      final getIt = GetIt.instance;
      if (getIt.isRegistered<SharedPreferences>()) {
        getIt.unregister<SharedPreferences>();
      }
      getIt.registerSingleton<SharedPreferences>(prefs);
    }

    test('legacy keyPlace without keyMode means owner', () async {
      await useStore({keyPlace: 4});
      expect(SessionModeStore.mode, UserMode.owner);
      expect(SessionModeStore.ownerPlaceId, 4);
    });

    test('nothing stored means client', () async {
      await useStore({});
      expect(SessionModeStore.mode, UserMode.client);
    });

    test('worker mode stores its own place and drops the owner place', () async {
      await useStore({keyPlace: 4});
      await SessionModeStore.setWorker(9);
      expect(SessionModeStore.mode, UserMode.worker);
      expect(SessionModeStore.workerPlaceId, 9);
      expect(SessionModeStore.ownerPlaceId, isNull);
    });

    test('owner mode drops the worker place', () async {
      await useStore({keyWorkerPlace: 9, keyMode: 'worker'});
      await SessionModeStore.setOwner(4);
      expect(SessionModeStore.mode, UserMode.owner);
      expect(SessionModeStore.ownerPlaceId, 4);
      expect(SessionModeStore.workerPlaceId, isNull);
    });

    test('clear resets everything to client', () async {
      await useStore({keyMode: 'worker', keyWorkerPlace: 9, keyUserRoles: '{}'});
      await SessionModeStore.clear();
      expect(SessionModeStore.mode, UserMode.client);
      expect(SessionModeStore.workerPlaceId, isNull);
    });
  });
}
