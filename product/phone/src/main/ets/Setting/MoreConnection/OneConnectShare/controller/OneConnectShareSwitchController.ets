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

import { LogUtil } from '@ohos/settings.common/src/main/ets/utils/LogUtil';
import { CompCtrlParam, ComponentControl } from '@ohos/settings.common/src/main/ets/framework/model/SettingBaseModel';
import {
  notifyCompStateChange,
  SettingBaseState,
  SettingResultState,
  SettingStateType,
  SettingToggleState,
} from '@ohos/settings.common/src/main/ets/framework/model/SettingStateModel';
import { ItemResultType } from '@ohos/settings.common/src/main/ets/framework/model/SettingItemModel';
import { EventBus } from '@ohos/settings.common/src/main/ets/framework/common/EventBus';
import { OneConnectShareUtil } from '../util/OneConnectShareUtil';

const TAG: string = 'OneConnectShareSwitchController: ';

export class OneConnectShareSwitchController implements ComponentControl {
  private compId: string = '';
  private isChecked: boolean = false;
  private realStatus: boolean = false;

  private toggleStateChangeCallback = (toggleState: SettingToggleState) => {
    LogUtil.info(`${TAG} toggleStateChangeCallback, state: ${toggleState.state}`);
    if (!toggleState) {
      LogUtil.error(`${TAG} toggleState is invalid`);
      return;
    }
    if (toggleState.state === this.realStatus) {
      LogUtil.info(`${TAG} state equals realStatus, skip`);
      return;
    }
    this.setShareValue(toggleState.state);
  };

  private shareStatusChangeCallback = (isOn: boolean) => {
    LogUtil.info(`${TAG} shareStatusChangeCallback, isOn: ${isOn}`);
    this.isChecked = isOn;
    this.realStatus = isOn;
    this.refreshUi();
  };

  init(compParam: CompCtrlParam): void {
    LogUtil.info(`${TAG} init`);
    if (!compParam || !compParam.compId) {
      LogUtil.error(`${TAG} init fail, compParam is invalid`);
      return;
    }
    this.compId = compParam.compId;
    this.isChecked = OneConnectShareUtil.getInstance().getShareStatus();
    this.realStatus = this.isChecked;
    this.refreshUi();
    EventBus.getInstance().on(`${this.compId}.toggle`, this.toggleStateChangeCallback);
    OneConnectShareUtil.getInstance().register(this.shareStatusChangeCallback);
  }

  destroy(): void {
    LogUtil.info(`${TAG} destroy`);
    EventBus.getInstance().detach(`${this.compId}.toggle`, this.toggleStateChangeCallback);
    OneConnectShareUtil.getInstance().unregister(this.shareStatusChangeCallback);
  }

  private setShareValue(isOn: boolean): void {
    this.isChecked = isOn;
    this.refreshUi();
    OneConnectShareUtil.getInstance().setShareValue(isOn);
  }

  private refreshUi(): void {
    LogUtil.info(`${TAG} refreshUi, isChecked: ${this.isChecked}`);
    notifyCompStateChange(`${this.compId}`, new Map<SettingStateType, SettingBaseState>(
      [[SettingStateType.STATE_TYPE_ITEM_RESULT, {
        type: ItemResultType.RESULT_TYPE_TOGGLE,
        result: { state: this.isChecked } as SettingToggleState
      } as SettingResultState]]
    ));
  }
}
