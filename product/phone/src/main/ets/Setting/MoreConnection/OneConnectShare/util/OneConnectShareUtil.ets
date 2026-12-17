/*
 * Copyright (c) 2026 SwanLink (Jiangsu) Technology Development Co., LTD.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import oneConnectShare from '@ohos.oneConnect.fileShare';
import { BusinessError } from '@kit.BasicServicesKit';
import { LogUtil } from '@ohos/settings.common/src/main/ets/utils/LogUtil';

const TAG: string = 'OneConnectShareUtil: ';
const BUNDLE_NAME: string = 'com.ohos.settings';
const DEFAULT_OPEN_TIME: number = 10;

export type ShareStatusCallback = (isOn: boolean) => void;

export class OneConnectShareUtil {
  private static instance?: OneConnectShareUtil;
  private shareManager?: oneConnectShare.ShareManager;
  private callbacks: Set<ShareStatusCallback> = new Set<ShareStatusCallback>();
  private subscribed: boolean = false;

  private statusNotifyCallback: (isOn: boolean) => void = (isOn: boolean) => {
    LogUtil.info(`${TAG} shareStatusChange, isOn: ${isOn}`);
    this.callbacks.forEach((callback: ShareStatusCallback) => {
      callback(isOn);
    });
  };

  public static getInstance(): OneConnectShareUtil {
    if (!OneConnectShareUtil.instance) {
      OneConnectShareUtil.instance = new OneConnectShareUtil();
    }
    return OneConnectShareUtil.instance;
  }

  private getManager(): oneConnectShare.ShareManager | undefined {
    if (this.shareManager === undefined) {
      try {
        this.shareManager = oneConnectShare.createShareManager(BUNDLE_NAME);
        LogUtil.info(`${TAG} createShareManager result: ${this.shareManager !== undefined}`);
      } catch (err) {
        LogUtil.error(`${TAG} createShareManager failed: ${(err as BusinessError).message}`);
      }
    }
    return this.shareManager;
  }

  private releaseManager(): void {
    if (this.shareManager === undefined) {
      return;
    }
    try {
      if (this.subscribed) {
        this.shareManager.off('shareStatusChange');
        this.subscribed = false;
      }
      oneConnectShare.releaseShareManager(this.shareManager);
    } catch (err) {
      LogUtil.error(`${TAG} releaseShareManager failed: ${(err as BusinessError).message}`);
    }
    this.shareManager = undefined;
  }

  public getShareStatus(): boolean {
    try {
      return this.getManager()?.getShareStatus() || false;
    } catch (err) {
      LogUtil.error(`${TAG} getShareStatus failed: ${(err as BusinessError).message}`);
      return false;
    }
  }

  public setShareValue(isOn: boolean): void {
    LogUtil.info(`${TAG} setShareValue, isOn: ${isOn}`);
    try {
      if (isOn) {
        this.getManager()?.enableShare();
      } else {
        this.getManager()?.disableShare();
      }
    } catch (err) {
      LogUtil.error(`${TAG} setShareValue failed: ${(err as BusinessError).message}`);
    }
  }

  public getShareOpenTime(): number {
    try {
      return this.getManager()?.getShareOpenTime() ?? DEFAULT_OPEN_TIME;
    } catch (err) {
      LogUtil.error(`${TAG} getShareOpenTime failed: ${(err as BusinessError).message}`);
      return DEFAULT_OPEN_TIME;
    }
  }

  public setShareOpenTime(time: number): void {
    LogUtil.info(`${TAG} setShareOpenTime, time: ${time}`);
    try {
      this.getManager()?.setShareOpenTime(time);
    } catch (err) {
      LogUtil.error(`${TAG} setShareOpenTime failed: ${(err as BusinessError).message}`);
    }
  }

  public register(callback: ShareStatusCallback): void {
    this.callbacks.add(callback);
    if (this.subscribed) {
      return;
    }
    let manager: oneConnectShare.ShareManager | undefined = this.getManager();
    if (manager === undefined) {
      return;
    }
    try {
      manager.on('shareStatusChange', this.statusNotifyCallback);
      this.subscribed = true;
    } catch (err) {
      LogUtil.error(`${TAG} on shareStatusChange failed: ${(err as BusinessError).message}`);
    }
  }

  public unregister(callback: ShareStatusCallback): void {
    this.callbacks.delete(callback);
    if (this.callbacks.size === 0) {
      this.releaseManager();
    }
  }
}
