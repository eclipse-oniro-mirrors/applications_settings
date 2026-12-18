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

import { NavEntryKey } from '@ohos/settings.common/src/main/ets/utils/Consts';
import { PageLoader } from '@ohos/settings.common/src/main/ets/framework/common/PageLoader';
import { PageType, SettingPageModel } from '@ohos/settings.common/src/main/ets/framework/model/SettingPageModel';
import { GroupType } from '@ohos/settings.common/src/main/ets/framework/model/SettingGroupModel';
import {
  ItemDetailType,
  ItemResultType,
  ItemType,
  SettingIconType,
  SettingItemModel
} from '@ohos/settings.common/src/main/ets/framework/model/SettingItemModel';
import { PADDING_0 } from '@ohos/settings.common/src/main/ets/constant/StyleConstant';
import { settingPageBuilder } from '@ohos/settings.common/src/main/ets/framework/view/SettingPage';
import { OneConnectShareSwitchController } from './OneConnectShare/controller/OneConnectShareSwitchController';
import { OneConnectShareTimeController } from './OneConnectShare/controller/OneConnectShareTimeController';
import { SHARE_OPENING_TIME_ARRAY } from './OneConnectShare/constant/Constants';

function getShareSwitchItems(): SettingItemModel[] {
  let switchController = new OneConnectShareSwitchController();
  return [
    {
      id: 'switch_item',
      type: ItemType.ITEM_TYPE_STANDARD,
      title: { content: $r('app.string.oneConnectShare') },
      result: { type: ItemResultType.RESULT_TYPE_TOGGLE, result: { state: false } },
      compControl: switchController,
    }
  ];
}

function getShareTimeItems(): SettingItemModel[] {
  let timeController = new OneConnectShareTimeController();
  return [
    {
      id: 'share_opening_time_item',
      type: ItemType.ITEM_TYPE_STANDARD,
      title: { content: $r('app.string.share_opening_time') },
      detail: {
        type: ItemDetailType.DETAIL_TYPE_MENU,
        icon: $r('app.media.arrow_triangle_down_fill'),
        iconType: SettingIconType.ICON_TYPE_TIP,
        style: {
          width: 24,
          height: 24,
          fillColor: $r('sys.color.icon_tertiary'),
        },
        menu: {
          items: SHARE_OPENING_TIME_ARRAY,
          selectIcon: $r('app.media.ic_selected_ok'),
          onSelected: (index: number) => {
            OneConnectShareTimeController.updateShareOpenTime(index);
          },
          defaultFocus: 0,
        },
      },
      result: {
        type: ItemResultType.RESULT_TYPE_TEXT,
        result: { content: '' },
      },
      compControl: timeController,
    }
  ];
}

function oneConnectSharePage(): SettingPageModel {
  return {
    id: 'one_connect_share_settings',
    url: NavEntryKey.ONE_CONNECT_SHARE_ENTRY,
    type: PageType.PAGE_TYPE_STANDARD,
    title: $r('app.string.oneConnectShare'),
    layout: { padding: { top: PADDING_0 } },
    groups: [
      // 统一互联分享开关
      {
        id: 'switch_group',
        type: GroupType.GROUP_TYPE_STANDARD,
        items: getShareSwitchItems(),
      },
      // 开启时间
      {
        id: 'share_time_group',
        type: GroupType.GROUP_TYPE_STANDARD,
        items: getShareTimeItems(),
      },
    ],
  };
}

// 页面配置导入
PageLoader.load(NavEntryKey.ONE_CONNECT_SHARE_ENTRY, {
  configGenerator: oneConnectSharePage,
  pageBuilder: wrapBuilder(settingPageBuilder),
});
