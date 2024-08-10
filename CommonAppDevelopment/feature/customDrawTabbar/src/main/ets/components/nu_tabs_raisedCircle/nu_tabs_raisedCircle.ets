/**
 * TabItem 类型说明
 *
 *  text： tabs 展示的文字
 *  image：文字上方如果需要图片则使用
 *  selectImage: 当选中是展示的图片
 */
import { TabMenusInterface_IRequired } from '../../Types/TabMenusInterface';
import { getImageUrl } from '../../Utils/Functions';
import { componentUtils, inspector, PathShape } from '@kit.ArkUI';
import { ChamferInfo, raised_selectImageInfo } from '../../Utils/CirclClass';
import { nu_tabs_raisedCircle_select } from './nu_tabs_raisedCircle_select';

@Component
export struct nu_tabs_raisedCircle {
  /**
   * 当前选中项
   */
  @Link selectIndex: number;
  /**
   * Tabs 高度
   */
  @Prop TabHeight: number = 60;
  /**
   * 选项数据集合
   */
  @Link TabsMenu: TabMenusInterface_IRequired[];
  /**
   * 背景色
   */
  @Prop TabsBgColor: Color | number | string | Resource = Color.White;
  /**
   * 选中球填充色
   */
  @Prop TabsSelectBgColor: Color | number | string | Resource = "rgba(92, 187, 183,1)";
  /**
   * 字体颜色
   */
  @Prop TabsFontColor: Color | number | string | Resource = Color.Black;
  /**
   * 选中时字体颜色
   */
  @Prop TabsSelectFontColor: Color | number | string | Resource = Color.Black;
  // ***************************************************************
  /**
   * 凸圆信息
   */
  @State Chamfer: ChamferInfo | undefined = undefined;
  /**
   * 选中信息
   */
  @State selectImageInfo: raised_selectImageInfo | undefined = undefined;
  /**
   * tabs id
   */
  @State tabsId: string = `nu_raisedCircle_${new Date().getTime()}`;
  /**
   * 选中中间球 -- id
   */
  @State selectBodyId: string = `nu_tabItemSelectBody_${new Date().getTime()}`;
  /**
   * 每个选项 id 的前缀
   */
  @State tabItemId: string = `nu_tabItem_${new Date().getTime()}_`;
  /**
   * 每个选项中 image 的前缀
   */
  @State selectImageId: string = `nu_tabItemSelectImage_${new Date().getTime()}_`;
  tabsListener: inspector.ComponentObserver | undefined = undefined;
  selectImageListener: inspector.ComponentObserver | undefined = undefined;

  /**
   * 计算选中图时图片所需 Y 轴偏移量
   * @returns
   */
  getCountOffsetY() {
    if (this.selectImageInfo && this.Chamfer) {
      return this.selectImageInfo.getCenterOffsetY() -
        (this.Chamfer.CircleDiameter / 2 - this.Chamfer.CircleDiameter / 3)
    }
    return 0
  }

  /**
   * 获取 tabs 尺寸信息
   */
  getChamfer() {
    let onLayoutComplete: () => void = (): void => {
      let modePosition = componentUtils.getRectangleById(this.tabsId)
      if (modePosition.size) {
        this.Chamfer = new ChamferInfo(modePosition, this.TabsMenu.length)
        this.tabsListener?.off('draw')
      }
    }
    let FuncDraw = onLayoutComplete;
    this.tabsListener?.on('draw', FuncDraw)
  }

  /**
   * 获取第一个图片的 y 轴偏移量
   */
  getSelectOffsetY() {
    let onLayoutComplete: () => void = (): void => {
      let modePosition = componentUtils.getRectangleById(`${this.selectImageId}0`)
      if (modePosition.size) {
        this.selectImageInfo = new raised_selectImageInfo(modePosition);
        this.selectImageListener?.off('draw')
      }
    }
    let FuncDraw = onLayoutComplete;
    this.selectImageListener?.on('draw', FuncDraw)
  }

  aboutToAppear(): void {
    this.tabsListener = inspector.createComponentObserver(this.tabsId)
    this.getChamfer()
    this.selectImageListener = inspector.createComponentObserver(`${this.selectImageId}0`)
    this.getSelectOffsetY()

  }

  build() {
    RelativeContainer() {
      /**
       * 每个选项
       */
      ForEach(this.TabsMenu || [], (item: TabMenusInterface_IRequired, index: number) => {
        this.nu_tabItem(item, index)
      })
      /**
       * 选中时候的 球
       */
      // this.TabItemSelect()
      if (this.Chamfer) {
        nu_tabs_raisedCircle_select({
          TabHeight: this.TabHeight,
          selectIndex: this.selectIndex,
          Chamfer: this.Chamfer,
          selectBodyId: this.selectBodyId,
          tabItemId: this.tabItemId,
          tabsBgColor: this.TabsBgColor,
          tabsSelectBgColor: this.TabsSelectBgColor,
        })
      }
    }
    .width("100%")
    .height(this.TabHeight)
    .backgroundColor(this.TabsBgColor)
    .id(this.tabsId)
  }

  /**
   * 每个选项的样式
   * @param { TabMenusInterface_IRequired } item - 选项的数据
   * @param { number } index - 下标
   */
  @Builder
  nu_tabItem(item: TabMenusInterface_IRequired, index: number) {
    Column() {
      // 有图显示
      if (item.image && this.Chamfer) {
        // TODO：这里留着后续增加无图标也可以使用这个样式
        Image(getImageUrl(item as TabMenusInterface_IRequired, index, this.selectIndex))
          .size({
            width: this.Chamfer.CircleDiameter / 2,
            height: this.Chamfer.CircleDiameter / 2
          })
          .interpolation(ImageInterpolation.High)
          .offset({
            y: this.selectIndex == index ? -(this.getCountOffsetY()) : 0,
          })
          .id(`${this.selectImageId}${index}`)
      }
      Text(item.text)
        .fontColor(this.selectIndex == index ? (item.TabsSelectFontColor || this.TabsSelectFontColor) :
          (item.TabsFontColor || this.TabsFontColor))
    }
    .onClick(() => {
      animateTo({
        duration: 1000
      }, () => {
        this.selectIndex = index
      })
    })
    .width(100 / this.TabsMenu.length + "%")
    .height("100%")
    .justifyContent(FlexAlign.Center)
    .id(`${this.tabItemId}${index}`)
    .alignRules({
      'left': {
        'anchor': index == 0 ? "__container__" : `${this.tabItemId}${index - 1}`,
        'align': index == 0 ? HorizontalAlign.Start : HorizontalAlign.End
      }
    })

  }
}
