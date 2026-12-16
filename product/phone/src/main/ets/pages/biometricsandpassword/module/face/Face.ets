import { Params } from '@ohos/settings.common/src/main/ets/core/controller/Controller';
import { osAccount } from '@kit.BasicServicesKit';
import { BiometricSettings } from '../BiometricSettings';

@Builder
export function FaceLoader($$: Params): void {
  Face();
}

@Component
export struct Face {
  build() {
    BiometricSettings({ authType: osAccount.AuthType.FACE })
  }
}
