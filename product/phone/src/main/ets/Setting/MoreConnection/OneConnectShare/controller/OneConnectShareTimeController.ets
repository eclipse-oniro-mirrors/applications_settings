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
  SettingSelectMenuState,
  SettingStateType,
} from '@ohos/settings.common/src/main/ets/framework/model/SettingStateModel';
import { ItemResultType } from '@ohos/settings.common/src/main/ets/framework/model/SettingItemModel';
import { OneConnectShareUtil } from '../util/OneConnectShareUtil';
import {
  SHARE_OPENING_TIME_10_MIN,
  SHARE_OPENING_TIME_UNLIMITED,
  SHARE_OPENING_TIME_ARRAY
} from '../constant/Constants';

const TAG: string = 'OneConnectShareTimeController: ';

export class OneConnectShareTimeController implements ComponentControl {
  public static shareOpenTime: number = SHARE_OPENING_TIME_10_MIN;
  private compId: string = '';

  public static updateShareOpenTime(index: number): void {
    LogUtil.info(`${TAG} updateShareOpenTime, index: ${index}`);
    let time: number = index === 0 ? SHARE_OPENING_TIME_10_MIN : SHARE_OPENING_TIME_UNLIMITED;
    OneConnectShareUtil.getInstance().setShareOpenTime(time);
    OneConnectShareTimeController.shareOpenTime = time;
  }

  init(compParam: CompCtrlParam): void {
    LogUtil.info(`${TAG} init`);
    if (!compParam || !compParam.compId) {
      LogUtil.error(`${TAG} init fail, compParam is invalid`);
      return;
    }
    this.compId = compParam.compId;
    OneConnectShareTimeController.shareOpenTime = OneConnectShareUtil.getInstance().getShareOpenTime();
    this.refreshUi();
  }

  destroy(): void {
    LogUtil.info(`${TAG} destroy`);
  }

  public getShareOpenTimeResourceStr(time: number): ResourceStr {
    return time === SHARE_OPENING_TIME_UNLIMITED ? $r('app.string.share_opening_time_unlimited') :
    $r('app.string.share_opening_time_minutes', time);
  }

  private getSelectedIndex(): number {
    return OneConnectShareTimeController.shareOpenTime === SHARE_OPENING_TIME_UNLIMITED ? 1 : 0;
  }

  private refreshUi(): void {
    LogUtil.info(`${TAG} refreshUi, shareOpenTime: ${OneConnectShareTimeController.shareOpenTime}`);
    notifyCompStateChange(this.compId, new Map<SettingStateType, SettingBaseState>([
      [SettingStateType.STATE_TYPE_ITEM_RESULT, {
        type: ItemResultType.RESULT_TYPE_TEXT,
        result: { content: this.getShareOpenTimeResourceStr(OneConnectShareTimeController.shareOpenTime) }
      } as SettingResultState],
      [SettingStateType.STATE_TYPE_ITEM_MENU, {
        items: SHARE_OPENING_TIME_ARRAY,
        selectIcon: $r('app.media.ic_selected_ok'),
        onSelected: (index: number) => {
          LogUtil.info(`${TAG} onSelected, index: ${index}`);
          OneConnectShareTimeController.updateShareOpenTime(index);
          this.refreshUi();
        },
        defaultFocus: this.getSelectedIndex(),
      } as SettingSelectMenuState]
    ]));
  }
}
