/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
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

import { ViewItem } from './ViewItem';
import { ItemTypeConstants } from '../constants/CommonConstants';

const DATA_COUNT: number = 21;

const recommendTitle: string[] =
  ['温馨住宿，如家体验。', '壮美风光，一路向前。',
    '杭州五星国际酒店', '合肥骆岗城市中央公园',
    '时尚简约笔记本', '深圳桔钓沙莱华度假酒店',
    '舒适住宿，物超所值。'];

const recommendCoverImage: Resource[] =
  [$r("app.media.node_pool_hotel1"), $r("app.media.node_pool_travel2"),
    $r("app.media.node_pool_hotel3"), $r("app.media.node_pool_photography4"),
    $r("app.media.node_pool_product2"), $r("app.media.node_pool_hotel7"),
    $r("app.media.node_pool_hotel6")];

const recommendPositionTitle: string[] = ['米堆冰川', '然乌湖', '杭州', '合肥', '苏州', '武汉', '深圳'];

const recommendUserIcon: Resource[] =
  [$r('app.media.user1'), $r('app.media.user2'),
    $r('app.media.user3'), $r('app.media.user4'),
    $r('app.media.user5'), $r('app.media.user6'),
    $r('app.media.user7')];

const recommendUserName: string[] = ['晨曦微露', '星辰旅人', '风语者', '梦幻泡泡', '墨流苏', '极速闪电', '森林秘境'];

const recommendLikeCount: number[] = [900, 530, 630, 1220, 5387, 1320, 455];

const recommendItemType: string[] =
  [ItemTypeConstants.TYPE_UNIVERSAL, ItemTypeConstants.TYPE_RAIDERS, ItemTypeConstants.TYPE_TRAVEL_IMAGE,
    ItemTypeConstants.TYPE_TRAVEL_VIDEO, ItemTypeConstants.TYPE_SCENE, ItemTypeConstants.TYPE_HOTEL,
    ItemTypeConstants.TYPE_RENT];

// 推荐
export function recommendData(): ViewItem[] {
  const data: ViewItem[] = [];
  for (let i = 0; i < DATA_COUNT; i++) {
    const viewItem: ViewItem = new ViewItem();
    viewItem.index = i;
    viewItem.type = recommendItemType[i%recommendItemType.length];
    viewItem.title = recommendTitle[i%recommendTitle.length];
    viewItem.coverImage = recommendCoverImage[i%recommendCoverImage.length];
    viewItem.positionIcon = $r('app.media.position_icon');
    viewItem.positionTitle = recommendPositionTitle[i%recommendPositionTitle.length];
    viewItem.userIcon = recommendUserIcon[i%recommendUserIcon.length];
    viewItem.userName = recommendUserName[i%recommendUserName.length];
    viewItem.likeIcon = $r("app.media.like_unselected");
    viewItem.likeCount = recommendLikeCount[i%recommendLikeCount.length];
    viewItem.rankTitle = '人气精选榜 Top100';
    viewItem.price = '2400';
    viewItem.score = '4.9分';
    viewItem.comment = '2345条评论';
    viewItem.des = '团购价|3人成团'
    data.push(viewItem);
  }
  return data;
}

// 攻略
const guideTitle: string[] =
  ['澳大利亚最大城市，海港美丽。', '山水甲天下，风景如画古城。',
    '高原湖泊众多，风光旖旎。', '古都新貌，繁华依旧。',
    '永恒之城，历史与艺术的宝库。', '知识的海洋，文化的殿堂',
    '海港城璀璨，歌剧院闻名。'];

const guidePositionTitle: string[] = ['香港', '桂林', '青海', '北京', '苏州', '武汉', '悉尼'];

const guideCoverImage: Resource[] =
  [$r("app.media.node_pool_raiders1"), $r("app.media.node_pool_raiders2"),
    $r("app.media.node_pool_raiders3"), $r("app.media.node_pool_raiders4"),
    $r("app.media.node_pool_raiders5"), $r("app.media.node_pool_raiders6"),
    $r("app.media.node_pool_raiders1")];

const guideItemType: string[] =
  [ItemTypeConstants.TYPE_UNIVERSAL, ItemTypeConstants.TYPE_TRAVEL_IMAGE, ItemTypeConstants.TYPE_TRAVEL_IMAGE,
    ItemTypeConstants.TYPE_TRAVEL_VIDEO, ItemTypeConstants.TYPE_HOTEL, ItemTypeConstants.TYPE_UNIVERSAL,
    ItemTypeConstants.TYPE_UNIVERSAL];

export function guideData(): ViewItem[] {
  const data: ViewItem[] = [];
  for (let i = 0; i < DATA_COUNT; i++) {
    const viewItem: ViewItem = new ViewItem();
    viewItem.index = i;
    viewItem.type = guideItemType[i%recommendItemType.length];
    viewItem.title = guideTitle[i%guideTitle.length];
    viewItem.coverImage = guideCoverImage[i%guideCoverImage.length];
    viewItem.positionIcon = $r('app.media.position_icon');
    viewItem.positionTitle = guidePositionTitle[i%guidePositionTitle.length];
    viewItem.userIcon = recommendUserIcon[i%recommendUserIcon.length];
    viewItem.userName = recommendUserName[i%recommendUserName.length];
    viewItem.likeIcon = $r("app.media.like_unselected");
    viewItem.likeCount = recommendLikeCount[i%recommendLikeCount.length];
    viewItem.rankTitle = '人气精选攻略 No.3';
    viewItem.price = '1400';
    viewItem.score = '4.7分';
    viewItem.comment = '3733条评论';
    viewItem.des = '含导游服务|最多35人团'
    data.push(viewItem);
  }
  return data;
}

// 旅行家
const outTravelTitle: string[] =
  ['五岳之首，雄伟壮观。', '壮美风光，一路向前。',
    '热带海滨城市，风光旖旎。', '鼓浪屿，历史文化名岛。',
    '杭州明珠，山水画卷。', '金融中心，摩天大楼林立。',
    '五岳之首，雄伟壮观。'];

const outTravelPositionTitle: string[] = ['大兴安岭', '然乌湖', '三亚', '福建', '苏州', '武汉', '泰山'];

const outTravelItemType: string[] =
  [ItemTypeConstants.TYPE_UNIVERSAL, ItemTypeConstants.TYPE_RAIDERS, ItemTypeConstants.TYPE_TRAVEL_IMAGE,
    ItemTypeConstants.TYPE_TRAVEL_VIDEO, ItemTypeConstants.TYPE_TRAVEL_VIDEO, ItemTypeConstants.TYPE_HOTEL,
    ItemTypeConstants.TYPE_TRAVEL_VIDEO];

const outTravelCoverImage: Resource[] =
  [$r("app.media.node_pool_travel1"), $r("app.media.node_pool_travel2"),
    $r("app.media.node_pool_travel3"), $r("app.media.node_pool_travel4"),
    $r("app.media.node_pool_travel5"), $r("app.media.node_pool_travel6"),
    $r("app.media.node_pool_travel1")];


export function outTravelData(): ViewItem[] {
  const data: ViewItem[] = [];
  for (let i = 0; i < DATA_COUNT; i++) {
    const viewItem: ViewItem = new ViewItem();
    viewItem.index = i;
    viewItem.type = outTravelItemType[i%outTravelItemType.length];
    viewItem.title = outTravelTitle[i%outTravelTitle.length];
    viewItem.coverImage = outTravelCoverImage[i%outTravelCoverImage.length];
    viewItem.positionIcon = $r('app.media.position_icon');
    viewItem.positionTitle = outTravelPositionTitle[i%outTravelPositionTitle.length];
    viewItem.userIcon = recommendUserIcon[i%recommendUserIcon.length];
    viewItem.userName = recommendUserName[i%recommendUserName.length];
    viewItem.likeIcon = $r("app.media.like_unselected");
    viewItem.likeCount = recommendLikeCount[i%recommendLikeCount.length];
    viewItem.rankTitle = '全国必打卡景点榜 No.1';
    viewItem.score = '4.7分';
    viewItem.comment = '3733条评论';
    data.push(viewItem);
  }
  return data;
}

// 摄影
const photographyTitle: string[] =
  ['朝霞映红天际，美不胜收。', '云海翻腾，如梦似幻。',
    '夕阳西下，金光灿烂。', '浮云飘逸，变幻万千。',
    '广阔无垠，碧波荡漾。', '黄沙漫漫，辽阔无边。',
    '星光璀璨，紫韵流转。'];

const photographyPositionTitle: string[] = ['黄山', '天津', '杭州', '合肥', '北海银滩', '塔克拉玛干沙漠', '北极'];

const photographyItemType: string[] =
  [ItemTypeConstants.TYPE_UNIVERSAL, ItemTypeConstants.TYPE_TRAVEL_VIDEO, ItemTypeConstants.TYPE_TRAVEL_IMAGE,
    ItemTypeConstants.TYPE_TRAVEL_VIDEO, ItemTypeConstants.TYPE_TRAVEL_VIDEO, ItemTypeConstants.TYPE_TRAVEL_VIDEO,
    ItemTypeConstants.TYPE_TRAVEL_VIDEO];

const photographyCoverImage: Resource[] =
  [$r("app.media.node_pool_photography1"), $r("app.media.node_pool_photography2"),
    $r("app.media.node_pool_photography3"), $r("app.media.node_pool_photography4"),
    $r("app.media.node_pool_photography5"), $r("app.media.node_pool_photography6"),
    $r("app.media.node_pool_photography7")];

export function photographyData(): ViewItem[] {
  const data: ViewItem[] = [];
  for (let i = 0; i < DATA_COUNT; i++) {
    const viewItem: ViewItem = new ViewItem();
    viewItem.index = i;
    viewItem.type = photographyItemType[i%photographyItemType.length];
    viewItem.title = photographyTitle[i%photographyTitle.length];
    viewItem.coverImage = photographyCoverImage[i%photographyCoverImage.length];
    viewItem.positionIcon = $r('app.media.position_icon');
    viewItem.positionTitle = photographyPositionTitle[i%photographyPositionTitle.length];
    viewItem.userIcon = recommendUserIcon[i%recommendUserIcon.length];
    viewItem.userName = recommendUserName[i%recommendUserName.length];
    viewItem.likeIcon = $r("app.media.like_unselected");
    viewItem.likeCount = recommendLikeCount[i%recommendLikeCount.length];
    viewItem.rankTitle = '深圳必打卡景点榜 No.8';
    viewItem.price = '140';
    viewItem.score = '4.7分';
    viewItem.comment = '3733条评论';
    viewItem.des = '含导游服务|最多35人团'
    data.push(viewItem);
  }
  return data;
}

// 风景
const landscapeTitle: string[] =
  ['彩虹横贯，江山如画，美不胜收。', '小河潺潺，绿草如茵。',
    '夕阳西下，金光灿烂。', '傍晚静谧，美景令人心醉。',
    '绿草地上，牛马悠闲吃草。', '西湖荷花，夏日清雅绽放。',
    '苍山丛林密布，绿意盎然。'];

const landscapePositionTitle: string[] = ['黄山', '天津', '雨崩', '云南', '青海', '杭州', '大理'];

const landscapeItemType: string[] =
  [ItemTypeConstants.TYPE_UNIVERSAL, ItemTypeConstants.TYPE_TRAVEL_VIDEO, ItemTypeConstants.TYPE_TRAVEL_IMAGE,
    ItemTypeConstants.TYPE_TRAVEL_VIDEO, ItemTypeConstants.TYPE_TRAVEL_VIDEO, ItemTypeConstants.TYPE_TRAVEL_VIDEO,
    ItemTypeConstants.TYPE_TRAVEL_VIDEO];

const landscapeCoverImage: Resource[] =
  [$r("app.media.node_pool_sence1"), $r("app.media.node_pool_sence2"),
    $r("app.media.node_pool_sence3"), $r("app.media.node_pool_sence4"),
    $r("app.media.node_pool_sence5"), $r("app.media.node_pool_sence6"),
    $r("app.media.node_pool_sence7")];

export function landscapeData(): ViewItem[] {
  const data: ViewItem[] = [];
  for (let i = 0; i < DATA_COUNT; i++) {
    const viewItem: ViewItem = new ViewItem();
    viewItem.index = i;
    viewItem.type = landscapeItemType[i%landscapeItemType.length];
    viewItem.title = landscapeTitle[i%landscapeTitle.length];
    viewItem.coverImage = landscapeCoverImage[i%landscapeCoverImage.length];
    viewItem.positionIcon = $r('app.media.position_icon');
    viewItem.positionTitle = landscapePositionTitle[i%landscapePositionTitle.length];
    viewItem.userIcon = recommendUserIcon[i%recommendUserIcon.length];
    viewItem.userName = recommendUserName[i%recommendUserName.length];
    viewItem.likeIcon = $r("app.media.like_unselected");
    viewItem.likeCount = recommendLikeCount[i%recommendLikeCount.length];
    viewItem.rankTitle = '深圳必打卡景点榜 No.8';
    viewItem.price = '140';
    viewItem.score = '4.7分';
    viewItem.comment = '3733条评论';
    viewItem.des = '含导游服务|最多35人团'
    data.push(viewItem);
  }
  return data;
}

// 好物购
const goodThingTitle: string[] =
  ['便携电源，随时充电。', '移动办公，高效便捷。',
    '性价比高，功能实用。', '放松身心，舒适体验。',
    '高端配置，卓越性能。', '背负舒适，容量充足。',
    '便携电源，随时充电。'];

const goodThingItemType: string[] =
  [ItemTypeConstants.TYPE_UNIVERSAL, ItemTypeConstants.TYPE_SCENE, ItemTypeConstants.TYPE_SCENE,
    ItemTypeConstants.TYPE_UNIVERSAL, ItemTypeConstants.TYPE_SCENE, ItemTypeConstants.TYPE_UNIVERSAL,
    ItemTypeConstants.TYPE_SCENE];

const goodThingCoverImage: Resource[] =
  [$r("app.media.node_pool_product1"), $r("app.media.node_pool_product2"),
    $r("app.media.node_pool_product3"), $r("app.media.node_pool_product4"),
    $r("app.media.node_pool_product5"), $r("app.media.node_pool_product6"),
    $r("app.media.node_pool_product4")];

const goodThingScore: string[] = ['4.8分', '5.0分', '4.6分', '4.9分', '5.0分', '4.7分', '4.3分'];

const goodPrice: string[] = ['99', '5199', '3299', '14259', '10999', '129', '99'];

const goodRankTitle: string[] =
  ['充电宝性价比 No.1', '电脑笔记本性价比 No.1', '手机性价比 No.3', '按摩椅性价比 No.1', '手机性能 No.1',
    '便携双肩书包 No.5', '充电宝性价比 No.1',];

export function goodThingData(): ViewItem[] {
  const data: ViewItem[] = [];
  for (let i = 0; i < DATA_COUNT; i++) {
    const viewItem: ViewItem = new ViewItem();
    viewItem.index = i;
    viewItem.type = goodThingItemType[i%goodThingItemType.length];
    viewItem.title = goodThingTitle[i%goodThingTitle.length];
    viewItem.coverImage = goodThingCoverImage[i%goodThingCoverImage.length];
    viewItem.positionIcon = $r('app.media.position_icon');
    viewItem.positionTitle = recommendPositionTitle[i%recommendPositionTitle.length];
    viewItem.userIcon = recommendUserIcon[i%recommendUserIcon.length];
    viewItem.userName = recommendUserName[i%recommendUserName.length];
    viewItem.likeIcon = $r("app.media.like_unselected");
    viewItem.likeCount = recommendLikeCount[i%recommendLikeCount.length];
    viewItem.rankTitle = goodRankTitle[i%goodRankTitle.length];
    viewItem.price = goodPrice[i%goodPrice.length];
    viewItem.score = goodThingScore[i%goodThingScore.length];
    viewItem.comment = '3733条评论';
    viewItem.des = '好物推荐官为您精心挑选'
    data.push(viewItem);
  }
  return data;
}

// 酒店
const hotelTitle: string[] =
  ['温馨住宿，如家体验。', '民宿公寓，干净整洁。',
    '高端奢华，总统套房。', '地理位置优越，出行方便。',
    '安静舒适，一夜好眠。。', '设施齐全，环境优雅。',
    '房间整洁，服务周到。'];

const hotelItemType: string[] =
  [ItemTypeConstants.TYPE_UNIVERSAL, ItemTypeConstants.TYPE_HOTEL, ItemTypeConstants.TYPE_TRAVEL_VIDEO,
    ItemTypeConstants.TYPE_UNIVERSAL, ItemTypeConstants.TYPE_HOTEL, ItemTypeConstants.TYPE_TRAVEL_VIDEO,
    ItemTypeConstants.TYPE_HOTEL];

const hotelScore: string[] = ['4.8分', '5.0分', '4.6分', '4.9分', '5.0分', '4.7分', '4.3分'];

const hotelRankTitle: string[] =
  ['酒店住宿 TOP.10', '民宿住宿 TOP.10', '高端酒店 TOP.3', '环境卫生 TOP.10', '安静奢华 TOP.3',
    '酒店住宿 TOP.3', '服务好评 TOP.8'];

const hotelComment: string[] =
  ['3733条评论', '1233条评论', '633条评论', '753条评论', '1233条评论',
    '5433条评论', '3665条评论'];

const hotelCoverImage: Resource[] =
  [$r("app.media.node_pool_hotel1"), $r("app.media.node_pool_hotel2"),
    $r("app.media.node_pool_hotel3"), $r("app.media.node_pool_hotel4"),
    $r("app.media.node_pool_hotel5"), $r("app.media.node_pool_hotel6"),
    $r("app.media.node_pool_hotel7")];

export function hotelData(): ViewItem[] {
  const data: ViewItem[] = [];
  for (let i = 0; i < DATA_COUNT; i++) {
    const viewItem: ViewItem = new ViewItem();
    viewItem.index = i;
    viewItem.type = hotelItemType[i%hotelItemType.length];
    viewItem.title = hotelTitle[i%hotelTitle.length];
    viewItem.coverImage = hotelCoverImage[i%hotelCoverImage.length];
    viewItem.positionIcon = $r('app.media.position_icon');
    viewItem.positionTitle = recommendPositionTitle[i%recommendPositionTitle.length];
    viewItem.userIcon = recommendUserIcon[i%recommendUserIcon.length];
    viewItem.userName = recommendUserName[i%recommendUserName.length];
    viewItem.likeIcon = $r("app.media.like_unselected");
    viewItem.likeCount = recommendLikeCount[i%recommendLikeCount.length];
    viewItem.rankTitle = hotelRankTitle[i%hotelRankTitle.length];
    viewItem.score = hotelScore[i%hotelScore.length];
    viewItem.comment = hotelComment[i%hotelComment.length];
    data.push(viewItem);
  }
  return data;
}
