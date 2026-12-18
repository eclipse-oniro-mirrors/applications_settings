import { osAccount } from '@kit.BasicServicesKit';
import { util } from '@kit.ArkTS';
import faceAuth from '@ohos.userIAM.faceAuth';
import { PasswordUtil } from '@ohos/settings.common/src/main/ets/utils/PasswordUtil';
import { LogUtil } from '@ohos/settings.common/src/main/ets/utils/LogUtil';
import { PADDING_32, PADDING_52 } from '@ohos/settings.common/src/main/ets/constant/StyleConstant';
import { enrollmentHint, enrollmentError } from './EnrollmentHints';

enum EnrollmentStatus { ENTERING, SUCCESS, FAIL, NONE }
interface EnrollmentProgress { percentage?: string | number; }

@Component
export struct BiometricEnrollment {
  private TAG: string = 'BiometricEnrollment';
  @Prop authType: osAccount.AuthType = osAccount.AuthType.FACE;
  onComplete: () => void = () => {};
  @State private status: EnrollmentStatus = EnrollmentStatus.ENTERING;
  @State private message: ResourceStr = '';
  @State private xComponentRadius: number = 0;
  @State private isRecognize: boolean = false;
  @State private enterProgress: number = 0;
  @State private showProgress: boolean = false;
  @State private scaleFocus: number = 1;
  private xComponentWidth: number = 0;
  private xComponentController: XComponentController = new XComponentController();
  private xComponentSurfaceId: string = '';
  private faceManager: faceAuth.FaceAuthManager = new faceAuth.FaceAuthManager();
  private active: boolean = false;
  private refreshTimer: number = -1;
  private returnTimer: number = -1;

  aboutToAppear(): void {
    this.active = true;
    this.message = this.authType === osAccount.AuthType.FACE ?
      $r('app.string.face_input_box') : $r('app.string.finger_print_data_input');
  }

  aboutToDisappear(): void {
    this.active = false;
    clearTimeout(this.refreshTimer);
    clearTimeout(this.returnTimer);
    this.clearPreview();
    PasswordUtil.finishBiometricManagement();
  }

  private clearPreview(): void {
    if (this.authType === osAccount.AuthType.FACE) {
      try { this.faceManager.setSurfaceId('0'); }
      catch (error) { LogUtil.error(`clear enrollment preview: ${JSON.stringify(error)}`); }
    }
  }

  private statusText(): Resource {
    if (this.status === EnrollmentStatus.SUCCESS) { return $r('app.string.fp_enrolled_title'); }
    if (this.status === EnrollmentStatus.ENTERING) { return $r('app.string.auth_input_progress'); }
    return $r('app.string.fp_enrolled_fail_title');
  }

  private startEnrollment(): void {
    if (!this.active) { return; }
    const callback: osAccount.IIdmCallback = {
      onResult: (result: number, extraInfo: osAccount.RequestResult) => {
        LogUtil.info(`biometric enrollment type=${this.authType}, result=${result}`);
        if (!this.active) { return; }
        if (result === 0) {
          this.status = EnrollmentStatus.SUCCESS;
          this.message = '';
          this.enterProgress = 100;
          if (this.authType === osAccount.AuthType.FACE) { this.startAnimation(true); }
          this.returnTimer = setTimeout(() => { if (this.active) { this.onComplete(); } }, 1000);
        } else {
          this.status = result === 12300101 || result === 12300115 ? EnrollmentStatus.NONE : EnrollmentStatus.FAIL;
          this.message = enrollmentError(result);
          if (this.authType === osAccount.AuthType.FACE) { this.startAnimation(false); }
        }
      },
      onAcquireInfo: (module: number, acquire: number, extraInfo: Uint8Array) => {
        if (!this.active || this.status !== EnrollmentStatus.ENTERING) { return; }
        LogUtil.info(`biometric enrollment type=${this.authType}, acquire=${acquire}`);
        if ((this.authType === osAccount.AuthType.FACE && acquire === 10017) ||
          (this.authType === osAccount.AuthType.FINGERPRINT && acquire === 10005)) {
          this.decodeEnterProgress(extraInfo);
        }
        const tip = enrollmentHint(this.authType, acquire);
        if (tip) { this.message = tip; }
      }
    };
    try {
      if (this.authType === osAccount.AuthType.FACE) {
        this.faceManager.setSurfaceId('0');
        this.faceManager.setSurfaceId(this.xComponentSurfaceId);
        this.refreshTimer = setTimeout(() => {
          if (this.active && this.xComponentRadius === 0) { this.xComponentRadius = 1; }
        }, 300);
        PasswordUtil.enrollFace(callback);
      } else { PasswordUtil.enrollFingerprint(callback); }
    } catch (error) {
      LogUtil.error(`start biometric enrollment: ${JSON.stringify(error)}`);
      this.status = EnrollmentStatus.FAIL;
      this.message = enrollmentError(-1);
    }
  }

  private restart(): void {
    if (!this.active || this.status === EnrollmentStatus.ENTERING) { return; }
    clearTimeout(this.refreshTimer);
    clearTimeout(this.returnTimer);
    this.status = EnrollmentStatus.ENTERING;
    this.message = this.authType === osAccount.AuthType.FACE ?
      $r('app.string.face_input_box') : $r('app.string.finger_print_data_input');
    this.xComponentRadius = 0;
    this.isRecognize = false;
    this.enterProgress = 0;
    this.showProgress = false;
    this.startEnrollment();
  }

  private decodeEnterProgress(extraInfo: Uint8Array): void {
    try {
      const text = util.TextDecoder.create('utf-8').decodeToString(extraInfo);
      const data = JSON.parse(text) as EnrollmentProgress;
      const percentage = Number(data.percentage);
      if (Number.isFinite(percentage)) {
        this.enterProgress = Math.max(0, Math.min(100, percentage));
        if (this.authType === osAccount.AuthType.FACE && this.enterProgress > 0) { this.startAnimation(true); }
      }
    } catch (error) { LogUtil.error(`decode enrollment progress: ${JSON.stringify(error)}`); }
  }

  private startAnimation(isRecognize: boolean): void {
    if (this.isRecognize === isRecognize) { return; }
    this.isRecognize = isRecognize;
    this.showProgress = false;
    this.getUIContext().animateTo({ duration: 1000, curve: Curve.Linear, iterations: 1,
      playMode: PlayMode.Normal, onFinish: () => { if (this.active) { this.showProgress = this.isRecognize; } }
    }, () => { this.xComponentRadius = isRecognize ? this.xComponentWidth / 2 : 1; });
  }

  private getEnteredProgressImg(): Resource {
    if (this.enterProgress > 80) { return $r('app.media.ic_finger_progress_5'); }
    if (this.enterProgress > 60) { return $r('app.media.ic_finger_progress_4'); }
    if (this.enterProgress > 40) { return $r('app.media.ic_finger_progress_3'); }
    if (this.enterProgress > 20) { return $r('app.media.ic_finger_progress_2'); }
    return $r('app.media.ic_finger_progress_1');
  }

  @Builder
  getFaceView(){
    Column() {
      Text(this.statusText())
        .fontSize(20)
        .fontColor(Color.Black)
        .fontWeight(FontWeight.Medium)

      Stack() {
        if (this.showProgress) {
          Progress({ value: this.enterProgress, type: ProgressType.Ring })
            .style({
              strokeWidth: 8,
              enableSmoothEffect: true
            })
            .color(Color.Blue)
            .width('100%')
        }

        XComponent({
          id: 'faceEnrollPreview',
          type: XComponentType.SURFACE,
          controller: this.xComponentController
        })
          .width(`calc(100% - 24vp)`)
          .aspectRatio(1)
          .borderRadius(this.xComponentRadius)
          .onLoad(() => {
            this.xComponentSurfaceId = this.xComponentController.getXComponentSurfaceId();
            LogUtil.info(`${this.TAG} onLoad ${this.xComponentSurfaceId}`)
            this.startEnrollment();
          })
          .onAreaChange((oldValue: Area, newValue: Area) => {
            this.xComponentWidth = newValue.width as number;
          })

        if (!this.isRecognize) {
          Image($r('app.media.ic_face_focus'))
            .width(`calc(100% - 48vp)`)
            .aspectRatio(1)
            .scale({
              x: this.scaleFocus,
              y: this.scaleFocus,
            })
            .animation({
              duration: 1000,
              curve: Curve.FastOutLinearIn,
              iterations: -1,
              playMode: PlayMode.Alternate,
              onFinish: () => {
                this.scaleFocus = 1;
              }
            })
            .onAppear(() => {
              this.scaleFocus = 0.9;
            })
        }
      }.width('80%')
      .aspectRatio(1)

      Text(this.message)
        .fontSize(16)
        .fontColor(Color.Orange)

      Button($r('app.string.restart_data_input'))
        .fontSize(16)
        .fontColor(Color.White)
        .fontFamily('HarmonyOS Sans SC')
        .backgroundColor('#007CF7')
        .borderRadius(16)
        .padding({ start: PADDING_52, end: PADDING_52})
        .visibility(this.status === EnrollmentStatus.FAIL ? Visibility.Visible : Visibility.Hidden)
        .onClick(() => {
          this.restart();
        });

    }.padding({ bottom: PADDING_32 })
    .justifyContent(FlexAlign.SpaceAround)
    .height('100%')
    .width("100%")
  }

  @Builder
  getFingerPrintView(){
    Column() {
      Text(this.statusText())
        .fontSize(20)
        .fontColor(Color.Black)
        .fontWeight(FontWeight.Medium)

      Image(this.getEnteredProgressImg())
        .width('50%')
        .aspectRatio(1)

      Text(this.message)
        .fontSize(16)
        .fontColor(Color.Orange)

      Button($r('app.string.restart_data_input'))
        .fontSize(16)
        .fontColor(Color.White)
        .fontFamily('HarmonyOS Sans SC')
        .padding({ start: PADDING_52, end: PADDING_52})
        .backgroundColor('#007CF7')
        .borderRadius(16)
        .visibility(this.status === EnrollmentStatus.FAIL ? Visibility.Visible : Visibility.Hidden)
        .onClick(() => {
          this.restart();
        });
    }
    .padding({ bottom: PADDING_32 })
    .justifyContent(FlexAlign.SpaceAround)
    .height('100%')
    .width("100%")
    .onAppear(() => {

      this.startEnrollment();
    })
    .onDisAppear(() => {

    })
  }

  build() {
    Column() {
      if (this.authType === osAccount.AuthType.FACE) { this.getFaceView() }
      else { this.getFingerPrintView() }
    }.width('100%').height('100%')
  }
}
