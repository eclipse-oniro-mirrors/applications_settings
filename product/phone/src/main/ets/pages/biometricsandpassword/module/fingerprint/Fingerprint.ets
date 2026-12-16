import { Params } from '@ohos/settings.common/src/main/ets/core/controller/Controller';
import { osAccount } from '@kit.BasicServicesKit';
import { BiometricSettings } from '../BiometricSettings';

@Builder
export function FingerprintLoader($$: Params): void {
  Fingerprint();
}

@Component
export struct Fingerprint {
  build() {
    BiometricSettings({ authType: osAccount.AuthType.FINGERPRINT })
  }
}
