import { osAccount } from '@kit.BasicServicesKit';
import { BiometricEnrollment } from './BiometricEnrollment';
import { PADDING_10, PADDING_12, PADDING_15 } from '@ohos/settings.common/src/main/ets/constant/StyleConstant';
import { PasswordUtil } from '@ohos/settings.common/src/main/ets/utils/PasswordUtil';
import { ResourceUtil } from '@ohos/settings.common/src/main/ets/utils/ResourceUtil';
import { LogUtil } from '@ohos/settings.common/src/main/ets/utils/LogUtil';

@Component
export struct BiometricSettings {
  @Prop authType: osAccount.AuthType = osAccount.AuthType.FINGERPRINT;
  @State credentials: osAccount.EnrolledCredInfo[] = [];
  @State enrolling: boolean = false;
  @State busy: boolean = false;
  private active: boolean = false;

  aboutToAppear(): void {
    this.active = true;
    this.refreshCredentials();
  }

  aboutToDisappear(): void {
    this.active = false;
    PasswordUtil.finishBiometricManagement();
  }

  private showFailure(): void {
    this.getUIContext().getPromptAction().showToast({
      message: ResourceUtil.getStringSync($r('app.string.biometric_operation_failed')), duration: 2000
    });
  }

  private async refreshCredentials(): Promise<void> {
    try {
      const credentials = await PasswordUtil.getBiometricCredentials(this.authType);
      if (this.active) {
        this.credentials = credentials;
      }
    } catch (error) {
      if (this.active) { this.showFailure(); }
      LogUtil.error(`get biometric credentials: ${JSON.stringify(error)}`);
    }
  }

  private async createCredential(): Promise<void> {
    if (this.busy || this.enrolling) {
      return;
    }
    this.busy = true;
    try {
      const credentials = await PasswordUtil.getBiometricCredentials(this.authType);
      if (!this.active) { return; }
      this.credentials = credentials;
      const isFace = this.authType === osAccount.AuthType.FACE;
      if (credentials.length >= (isFace ? 1 : 5)) {
        this.getUIContext().getPromptAction().showToast({
          message: ResourceUtil.getStringSync(isFace ?
            $r('app.string.biometric_face_already_enrolled') :
            $r('app.string.biometric_fingerprint_limit')),
          duration: 2000
        });
        return;
      }
      const authenticated = await PasswordUtil.authenticateBiometricManagement();
      if (!this.active) {
        PasswordUtil.finishBiometricManagement();
        return;
      }
      if (!authenticated) {
        if (this.active) { this.showFailure(); }
        return;
      }
      this.enrolling = true;
    } catch (error) {
      if (this.active) { this.showFailure(); }
      PasswordUtil.finishBiometricManagement();
    } finally {
      this.busy = false;
    }
  }

  private confirmDelete(item: osAccount.EnrolledCredInfo): void {
    this.getUIContext().showAlertDialog({
      title: $r('app.string.biometric_delete_title'),
      message: $r('app.string.biometric_delete_message'),
      primaryButton: { value: $r('app.string.cancel'), action: () => {} },
      secondaryButton: {
        value: $r('app.string.biometric_delete'),
        action: () => { this.deleteCredential(item); }
      }
    });
  }

  private async deleteCredential(item: osAccount.EnrolledCredInfo): Promise<void> {
    if (this.busy || this.enrolling) {
      return;
    }
    this.busy = true;
    try {
      const authenticated = await PasswordUtil.authenticateBiometricManagement();
      if (!this.active || !authenticated) {
        PasswordUtil.finishBiometricManagement();
        this.busy = false;
        return;
      }
      PasswordUtil.deleteCred(item.credentialId, {
        onResult: (result: number, extraInfo: osAccount.RequestResult) => {
          PasswordUtil.finishBiometricManagement();
          this.busy = false;
          if (this.active) {
            this.getUIContext().getPromptAction().showToast({
              message: ResourceUtil.getStringSync(result === 0 ?
                $r('app.string.biometric_operation_success') : $r('app.string.biometric_operation_failed')),
              duration: 2000
            });
            this.refreshCredentials();
          }
        }
      });
    } catch (error) {
      PasswordUtil.finishBiometricManagement();
      this.busy = false;
      if (this.active) {
        this.getUIContext().getPromptAction().showToast({
          message: ResourceUtil.getStringSync($r('app.string.biometric_operation_failed')),
          duration: 2000
        });
      }
    }
  }

  @Builder
  private createEntry() {
    Row() {
      Text(this.authType === osAccount.AuthType.FACE ?
        $r('app.string.biometric_add_face') : $r('app.string.new_fingerprint_title'))
        .fontSize(16)
        .fontColor(Color.Black)
      Image($r('app.media.ic_settings_arrow'))
        .width(12).height(24)
        .margin({ left: $r('sys.float.padding_level2') })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .borderRadius($r('sys.float.corner_radius_level10'))
    .padding({ top: PADDING_10, bottom: PADDING_10, start: PADDING_15, end: PADDING_15 })
    .backgroundColor($r('sys.color.comp_background_list_card'))
    .enabled(!this.busy)
    .onClick(() => { this.createCredential(); })
  }

  private formatCredentialId(credentialId: Uint8Array): string {
    let value: string = '';
    for (let index = 0; index < credentialId.length; index++) {
      value += credentialId[index].toString(16).padStart(2, '0');
    }
    return value.slice(-8);
  }

  @Builder
  private credentialList() {
    Column({ space: 10 }) {
      Text(this.authType === osAccount.AuthType.FACE ?
        $r('app.string.biometric_face_list') :
        $r('app.string.biometric_fingerprint_count', this.credentials.length, 5))
        .fontSize(16)
        .fontColor(Color.Gray)
        .margin({ start: PADDING_10 })
      ForEach(this.credentials, (item: osAccount.EnrolledCredInfo, index: number) => {
        Row() {
          Text(this.authType === osAccount.AuthType.FACE ?
            $r('app.string.biometric_face_item', index + 1) :
            $r('app.string.biometric_finger_item', this.formatCredentialId(item.credentialId)))
            .fontSize(16)
            .fontColor(Color.Black)
          Image($r('app.media.ic_settings_arrow'))
            .width(12).height(24)
            .margin({ left: $r('sys.float.padding_level2') })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .borderRadius($r('sys.float.corner_radius_level10'))
        .padding({ top: PADDING_10, bottom: PADDING_10, start: PADDING_15, end: PADDING_15 })
        .backgroundColor($r('sys.color.comp_background_list_card'))
        .enabled(!this.busy)
        .onClick(() => { this.confirmDelete(item); })
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .visibility(this.credentials.length > 0 ? Visibility.Visible :
      (this.authType === osAccount.AuthType.FACE ? Visibility.Hidden : Visibility.None))
  }

  build() {
    NavDestination() {
      Column({ space: 15 }) {
        if (this.enrolling) {
          BiometricEnrollment({
            authType: this.authType,
            onComplete: () => {
              this.enrolling = false;
              this.refreshCredentials();
            }
          })
        } else {
          if (this.authType === osAccount.AuthType.FACE) {
            this.createEntry()
            this.credentialList()
          } else {
            this.credentialList()
            this.createEntry()
          }
        }
      }
      .width('100%')
      .padding({ top: PADDING_12, bottom: PADDING_12, start: PADDING_15, end: PADDING_15 })
      .alignItems(HorizontalAlign.Start)
      .height(this.enrolling ? '100%' : 'auto')
    }
    .title(this.enrolling ? (this.authType === osAccount.AuthType.FACE ?
      $r('app.string.face_input_name') : $r('app.string.new_fingerprint_title')) :
      (this.authType === osAccount.AuthType.FACE ?
        $r('app.string.biometric_face_title') : $r('app.string.fingerprint_settings_title')))
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
  }
}
