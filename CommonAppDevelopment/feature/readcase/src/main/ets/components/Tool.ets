import { promptAction, router } from "@kit.ArkUI";
import { MyDataSource } from "../util/MyDataSource";
import { Constants, THEME } from "../common/Index.constants";
import { IcolorItem, IReadList, ThemeColor } from "../model/Index.type";
import { LengthMetrics } from "@ohos.arkui.node";

@Extend(Text)
function titleStyle() {
  .fontSize(18)
  .padding({ left: 25, right: 25 })
}

@Component
export struct Tool {
  @Consume ('showTool')showTool: boolean;
  @Consume ('fontSize')fontSize: number;
  @Consume ('readList')readList: MyDataSource<IReadList>;
  @Consume('filpType') filpType: number;
  @Consume('ThemeColor') ThemeColor: ThemeColor;
  build() {
    Column() {
      Row() {
        Image($rawfile("svg/left.svg"))
          .fillColor(THEME[this.ThemeColor].fontColor)
          .width(40)
          .height(40)
          .margin({ left: 10 })
          .onClick(() => {
            promptAction.showToast({ message: "仅展示样式" });
          })
        Text('返回')
          .fontSize(20)
          .fontColor(THEME[this.ThemeColor].fontColor)
          .onClick(() => {
            promptAction.showToast({ message: "仅展示样式" });
            // router.back()
          })
      }
      .backgroundColor(THEME[this.ThemeColor].backgroundColor)
      .width('100%')
      .height(50)
      .transition({ translate: { x: 0, y: -50 } })

      Column()
        .width('100%')
        .layoutWeight(1)
        .onTouch(() => {
          animateTo({ duration: 200 }, () => {
            this.showTool = false
          })
        })
      Column() {
        Row() {
          Text("背景").titleStyle().fontColor(THEME[this.ThemeColor].fontColor)
          Row() {
            ForEach(THEME, (item: IcolorItem,index) => {
              Column().width(35).height(35)
                .borderRadius(50)
                .backgroundColor(THEME[index].ItemBackgroundColorActive)
                .border(this.ThemeColor==index?{width:2,color:THEME[index].fontColor}:{width:0})
                .onClick(()=>{
                  this.ThemeColor = index
                })
            }, (item: IcolorItem,index) => String(index))
          }
          .layoutWeight(1)
          .padding(4)
          .height(35)
          .borderRadius(50)
          .justifyContent(FlexAlign.SpaceBetween)
          .flexShrink(0)
        }
        .width('100%')
        .height(Constants.ITEM_HEIGHT)
        .padding({ right: 25 })
        Row() {
          Text("字号").titleStyle().fontColor(THEME[this.ThemeColor].fontColor)
          Row() {
            Text("A-")
              .fontColor(THEME[this.ThemeColor].fontColor)
              .fontWeight(FontWeight.Bold)
              .width("40%")
              .textAlign(TextAlign.Center)
              .fontSize(Constants.ITEM_FONTSIZE)
              .height(30)
              .borderRadius(50)
              .backgroundColor(THEME[this.ThemeColor].ItemBackgroundColor)
              .onClick(() => {
                if(this.fontSize<=18){
                  return promptAction.showToast({
                    message: '已经是最小字体~',
                  });
                }
                this.fontSize -=2
              })
            Text(String(this.fontSize)).fontColor(THEME[this.ThemeColor].fontColor)
            Text("A+")
              .fontColor(THEME[this.ThemeColor].fontColor)
              .fontWeight(FontWeight.Bold)
              .width("40%")
              .textAlign(TextAlign.Center)
              .fontSize(Constants.ITEM_FONTSIZE)
              .height(30)
              .borderRadius(50)
              .backgroundColor(THEME[this.ThemeColor].ItemBackgroundColor)
              .onClick(() => {
                if(this.fontSize>=40){
                  return promptAction.showToast({
                    message: '已经是最大字体~',
                  });
                }
                this.fontSize +=2
              })
          }
          .layoutWeight(1)
          .padding(4)
          .height(35)
          .borderRadius(50)
          .justifyContent(FlexAlign.SpaceBetween)
          .flexShrink(0)
        }
        .width('100%')
        .height(Constants.ITEM_HEIGHT)
        .padding({ right: 25 })
        Row() {
          Text("翻页").titleStyle().fontColor(THEME[this.ThemeColor].fontColor)
          Row() {
            Text("上下")
              .fontColor(THEME[this.ThemeColor].fontColor)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
              .fontSize(Constants.ITEM_FONTSIZE)
              .height(30)
              .borderRadius(50)

              .backgroundColor(this.filpType == 0 ? THEME[this.ThemeColor].ItemBackgroundColorActive : "")
              .onClick(() => {
                this.filpType = 0
              })
            Text("左右")
              .fontColor(THEME[this.ThemeColor].fontColor)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
              .fontSize(Constants.ITEM_FONTSIZE)
              .height(30)
              .borderRadius(50)
              .backgroundColor(this.filpType == 1 ? THEME[this.ThemeColor].ItemBackgroundColorActive : "")
              .onClick(() => {
                this.filpType = 1
              })
          }
          .layoutWeight(1)
          .padding(4)
          .backgroundColor(THEME[this.ThemeColor].ItemBackgroundColor)
          .height(35)
          .borderRadius(50)
        }
        .width('100%')
        .height(Constants.ITEM_HEIGHT)
        .padding({ right: 25 })
      }.transition({ translate: { x: 0, y: 60 } })
      .backgroundColor(THEME[this.ThemeColor].backgroundColor)
      .padding({ bottom: 20 ,top:10})
      .border({width:{
        top:LengthMetrics.vp(2),
      },color:{top:"rgba(200, 200, 200,0.5)"}})
    }.justifyContent(FlexAlign.SpaceBetween)
    .height('100%')
    .width('100%')
  }
}