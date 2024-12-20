import { THEME } from "../common/Index.constants";
import { ReadInfo } from "../model/Index.type";


@Component
export struct UpDown {
  @Consume('ReadInfo') ReadInfo: ReadInfo;
  @Consume('fontSize') fontSize: number;
  @Consume('lineHeight') lineHeight: string;
  @Consume('ThemeColor') ThemeColor: number;
  scroller: Scroller = new Scroller()

  build() {
    Scroll(this.scroller) {
      Column() {
        Text(this.ReadInfo.content).fontSize(this.fontSize).lineHeight(this.lineHeight)
          .fontColor(THEME[this.ThemeColor].fontColor)
      }.padding(20)
    }
  }
}