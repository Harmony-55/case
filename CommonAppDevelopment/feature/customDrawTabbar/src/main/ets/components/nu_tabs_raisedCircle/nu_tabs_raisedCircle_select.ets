import { PathShape } from '@kit.ArkUI';
import { TabItemSelect_type } from '../../Types/RaisedCircleTypes';
import { ChamferInfo } from '../../Utils/CirclClass';

/**
 * 渲染选中时凸起圆
 */
@Builder
export function nu_tabs_raisedCircle_select(TabItemSelectOptions: TabItemSelect_type) {
  RelativeContainer() {
    // 选中时凸起的圆
    Column()
      .aspectRatio(1)
      .height(TabItemSelectOptions.Chamfer.CircleDiameter)
      .borderRadius(TabItemSelectOptions.Chamfer.CircleDiameter / 2)
      .borderWidth(TabItemSelectOptions.Chamfer.CircleDiameter * 0.1)
      .borderColor(TabItemSelectOptions.tabsBgColor)// .backgroundColor(Color.Blue)
      .radialGradient({
        center: [TabItemSelectOptions.Chamfer.CircleDiameter / 2, TabItemSelectOptions.Chamfer.CircleDiameter / 2],
        radius: TabItemSelectOptions.Chamfer.CircleDiameter / 2,
        colors: [[TabItemSelectOptions.tabsSelectBgColor,
          (TabItemSelectOptions.Chamfer.CircleDiameter - 10) / TabItemSelectOptions.Chamfer.CircleDiameter],
          [Color.Transparent,
            (TabItemSelectOptions.Chamfer.CircleDiameter - 10) / TabItemSelectOptions.Chamfer.CircleDiameter]]

      })
      .id(TabItemSelectOptions.selectBodyId)


    if (TabItemSelectOptions.Chamfer) {
      // 俩边平滑处理 -- 左边
      Column()
        .width(TabItemSelectOptions.Chamfer.ChamferXY[0])
        .height(TabItemSelectOptions.Chamfer.ChamferXY[1])
        .radialGradient({
          center: [0, 0],
          radius: TabItemSelectOptions.Chamfer.ChamferRadius,
          colors: [[Color.Transparent, 0.0], [Color.Transparent, 1], [TabItemSelectOptions.tabsBgColor, 1]]
        })
        .clipShape(new PathShape({
          commands: `M0 0 L0 ${vp2px(TabItemSelectOptions.Chamfer.ChamferXY[1])}   L${vp2px(TabItemSelectOptions.Chamfer.ChamferXY[0])} ${vp2px(TabItemSelectOptions.Chamfer.ChamferXY[1])} Z`
        }))
        .zIndex(-1)
        .alignRules({
          'right': { 'anchor': TabItemSelectOptions.selectBodyId, 'align': HorizontalAlign.Center },
          "bottom": { 'anchor': TabItemSelectOptions.selectBodyId, 'align': VerticalAlign.Center }
        })
      // 俩边平滑处理 -- 右边
      Column()
        .width(TabItemSelectOptions.Chamfer.ChamferXY[0])
        .height(TabItemSelectOptions.Chamfer.ChamferXY[1])
        .radialGradient({
          center: [TabItemSelectOptions.Chamfer.ChamferXY[0], 0],
          radius: TabItemSelectOptions.Chamfer.ChamferRadius,
          colors: [[Color.Transparent, 0.0], [Color.Transparent, 1], [TabItemSelectOptions.tabsBgColor, 1]]
        })
        .clipShape(new PathShape({
          commands: `M0 ${vp2px(TabItemSelectOptions.Chamfer.ChamferXY[1])}  L${vp2px(TabItemSelectOptions.Chamfer.ChamferXY[0])} 0 L${vp2px(TabItemSelectOptions.Chamfer.ChamferXY[0])} ${vp2px(TabItemSelectOptions.Chamfer.ChamferXY[1])} Z`
        }))
        .zIndex(-1)
        .alignRules({
          'left': { 'anchor': TabItemSelectOptions.selectBodyId, 'align': HorizontalAlign.Center },
          "bottom": { 'anchor': TabItemSelectOptions.selectBodyId, 'align': VerticalAlign.Center }
        })
    }

  }
  .width("auto")
  .offset({
    x: -(TabItemSelectOptions.Chamfer.CircleDiameter / 2),
    y: -(TabItemSelectOptions.Chamfer.CircleDiameter / 3)
  })
  .zIndex(-1)
  .alignRules({
    'left': {
      'anchor': `${TabItemSelectOptions.tabItemId}${TabItemSelectOptions.selectIndex}`,
      'align': HorizontalAlign.Center
    }
  })
}