import { MyDataSource } from "../util/MyDataSource";
import { THEME } from "../common/Index.constants";
import { IReadList, ReadInfo } from "../model/Index.type";


@Component
export struct LeftRight {
  @Consume('ReadInfo') ReadInfo: ReadInfo;
  @Consume('readList') readList: MyDataSource<IReadList>;
  @Consume('fontSize') fontSize: number;
  @Consume('lineHeight') lineHeight: string;
  @Consume('swiperIndex') swiperIndex: number;
  @Consume('ThemeColor') ThemeColor: number;

  scroller: Scroller = new Scroller()

  build() {
    Column(){
      Swiper() {
        LazyForEach(this.readList, (item: IReadList) => {
          Text(item.text).fontSize(this.fontSize).lineHeight(this.lineHeight).width('100%').align(Alignment.Top).padding(20)
            .fontColor(THEME[this.ThemeColor].fontColor)
        }, (item: string) => item)
      }.layoutWeight(1)
      .indicator(false)
      .loop(false)
      .width("100%")
      .index(this.swiperIndex)
    }
  }
}