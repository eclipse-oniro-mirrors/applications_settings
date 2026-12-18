import { osAccount } from '@kit.BasicServicesKit';

export function enrollmentHint(authType: osAccount.AuthType, code: number): Resource | undefined {
  if (authType === osAccount.AuthType.FACE) {
    switch (code) {
      case 1: return $r('app.string.auth_face_tip_light_strong');
      case 2: return $r('app.string.auth_face_tip_dark_strong');
      case 3: return $r('app.string.auth_face_tip_too_close');
      case 4: return $r('app.string.auth_face_tip_too_far');
      case 5: return $r('app.string.auth_face_tip_equipment_high');
      case 6: return $r('app.string.auth_face_tip_equipment_low');
      case 7: return $r('app.string.auth_face_tip_equipment_right');
      case 8: return $r('app.string.auth_face_tip_equipment_left');
      case 9: return $r('app.string.auth_face_tip_too_fast');
      case 10: return $r('app.string.auth_face_tip_up_to_it');
      case 11: return $r('app.string.auth_face_tip_not_info');
      case 10001: return $r('app.string.auth_face_tip_detection_failed');
      case 10002: return $r('app.string.auth_face_tip_turn_left');
      case 10003: return $r('app.string.auth_face_tip_turn_top');
      case 10004: return $r('app.string.auth_face_tip_turn_right');
      case 10005: return $r('app.string.auth_face_tip_turn_downward');
      case 10006: return $r('app.string.auth_face_tip_many_copies');
      case 10007: return $r('app.string.auth_face_tip_many_shadow');
      case 10008: return $r('app.string.auth_face_tip_boundary');
      case 10009: return $r('app.string.auth_face_tip_switch');
      case 10010: return $r('app.string.auth_face_tip_detection');
      case 10011: return $r('app.string.auth_face_tip_upper_right');
      case 10012: return $r('app.string.auth_face_tip_upper_left');
      case 10013: return $r('app.string.auth_face_tip_lower_right');
      case 10014: return $r('app.string.auth_face_tip_lower_left');
      case 10016: return $r('app.string.auth_face_tip_angle_correct');
      case 10017: return $r('app.string.auth_face_tip_input');
      case 10018: return $r('app.string.auth_face_tip_success');
      case 10019: return $r('app.string.auth_face_tip_mute_disabled');
      case 10020: return $r('app.string.auth_face_tip_privacy_disabled');
      case 10021: return $r('app.string.auth_face_tip_camera_occupation');
    }
  } else {
    switch (code) {
      case 1: return $r('app.string.auth_finger_print_tip_dirt');
      case 2: return $r('app.string.auth_finger_print_tip_noise');
      case 3: return $r('app.string.auth_finger_print_tip_part');
      case 4: return $r('app.string.auth_finger_print_tip_incomplete');
      case 5: return $r('app.string.auth_finger_print_tip_cannot_read');
      case 7: return $r('app.string.auth_finger_print_tip_press');
      case 10002: return $r('app.string.auth_finger_print_tip_press');
      case 10003: return $r('app.string.auth_finger_print_tip_entered');
      case 10004: return $r('app.string.auth_finger_print_tip_damp');
      case 10005: return $r('app.string.auth_face_tip_input');
    }
  }
  return undefined;
}

export function enrollmentError(code: number): Resource {
  switch (code) {
    case 12500001: return $r('app.string.auth_user_failed');
    case 12500005: return $r('app.string.auth_type_not_supported');
    case 12500006: return $r('app.string.auth_levels_not_supported');
    case 12500010: return $r('app.string.auth_not_pass_pattern');
    case 12500013: return $r('app.string.auth_not_pass_expired');
    case 12500000: return $r('app.string.auth_successful_identification');
    case 12300001: return $r('app.string.auth_service_anomaly');
    case 12300002: return $r('app.string.auth_invalid');
    case 12300003: return $r('app.string.auth_account_not_found');
    case 12300008: return $r('app.string.auth_restricted');
    case 12300101: return $r('app.string.auth_token_invalid');
    case 12300106: return $r('app.string.auth_type_not_supported');
    case 12300109: return $r('app.string.auth_operation_cancel');
    case 12300111: return $r('app.string.auth_operation_timeout');
    case 12300112: return $r('app.string.auth_service_busy');
    case 12300115: return $r('app.string.auth_voucher_max');
    case 12300116: return $r('app.string.auth_voucher_failed');
    case 12300102: return $r('app.string.auth_voucher_null');
    case 12300105: return $r('app.string.auth_not_trust');
    case 12300110: return $r('app.string.auth_locked');
    case 12300117: return $r('app.string.auth_pin_timeout');
    default: return $r('app.string.fp_enrolled_fail_title');
  }
}
