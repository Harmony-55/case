import display from '@ohos.display';
import { ReadInfo, IReadInfo, IReadList, ThemeColor, } from '../model/Index.type';
import { readPageApi } from '../api/Book';
import { promptAction, window } from '@kit.ArkUI';
import { UpDown } from '../components/UpDown';
import { MyDataSource } from '../util/MyDataSource';
import { LeftRight } from '../components/LeftRight';
import { Tool } from '../components/Tool';
import { throttle } from '../util/utils';
import { THEME } from '../common/Index.constants';
import { common } from '@kit.AbilityKit';
import { emitter } from '@kit.BasicServicesKit';

/**
 * 功能描述: 本示例展示小说阅读器 支持翻页，字体大小修改，换主题。
 *
 * 场景一: 左右翻页并动态计算每页字数
 * 实现原理：
 * 1.获取屏幕高度，宽度。
 * 2.计算每行的字数和每一页的行数。
 * 3.计算每行的字数和每一页的行数。
 * 4.计算好的数据储存在readList中。
 * 5.readList数据渲染在Swiper中，并使用LazyForEach懒加载。
 * 6.Watch监听'fontSize'，当字体大小改变的时候，执行initReadListBefore方法动态计算出每一页的字数。
 * 7.添加防抖防止连续点击造成重复渲染。
 *
 * 场景二 ：主题切换
 * 实现原理：
 * 1. 使用@Provide @Consume 实现组件中响应式传值。
 * 2. 使用枚举定义颜色主题为white,primrose,pistachio,black
 * 3. 使用常量定义各个主体色下的字体颜色，背景颜色，工具条子项颜色，工具条子项选中颜色
 * 4. 改变@Provide监听的ThemeColor变量时候，样式会同步进行改变。
 */
@Component
export struct ReadCaseMainPage {
  book_id: number = 0
  // 导航栏高度
  @State statusBarHeight: number = 0
  // @State ReadInfo: ReadInfo = new ReadInfo()
  @Provide('showTool') showTool: boolean = false
  // 书籍信息
  @Provide('ReadInfo') ReadInfo: ReadInfo = new ReadInfo()
  //  翻页方式0上下，1左右
  @Provide('filpType') filpType: number = 1
  // 主题色
  @Provide('ThemeColor') ThemeColor: ThemeColor = ThemeColor.white
  // 字体大小
  @Provide('fontSize') @Watch('initReadListBefore') fontSize: number = 20
  // 行高
  @Provide('lineHeight') lineHeight: string = "200%"
  // 左右翻页渲染列表
  @Provide('readList') readList: MyDataSource<IReadList> = new MyDataSource<IReadList>()
  // 左右翻页index
  @Provide('swiperIndex') swiperIndex: number = 0
  private screenWidth: number = px2vp(display.getDefaultDisplaySync().width) - 40;
  private screenHeight: number = 0;
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  private windowClass: window.Window | null = null;

  aboutToAppear() {
    this.getRead()
    this.initTop()
  }

  aboutToDisappear(): void {
    this.windowClass?.setWindowSystemBarEnable(['status', 'navigation']);
    // 设置沉浸式全屏
    this.windowClass?.setWindowLayoutFullScreen(false)
  }

  /**
   *   初始化左右翻页列表前
   */
  initReadListBefore() {
    if (this.filpType !== 1) {
      return
    }
    throttle(() => {
      this.readList.resetData()
      setTimeout(() => {
        this.initReadList()
      }, 10)
    })
  }

  /**
   *   初始化左右翻页列表
   */
  initReadList() {
    let wordW: number = this.fontSize
    //一行字数
    let rowNum: number = Math.floor(this.screenWidth / wordW)
    //一页行数
    let colNum: number = Math.floor(this.screenHeight / (this.fontSize * 2))
    // 文本临时数组
    let arr: string[] = this.ReadInfo.content.split("\n")
    // 当前页面的行数
    let pageRow: number = 0
    // 当前计算的页数
    let pageNum: number = 0
    // 当前页面结束index
    let endIndex: number = 0
    // 未分页数据
    let notSetData: string
    arr.forEach((item: string, index: number) => {
      // 最后一项
      if (index + 1 == arr.length) {
        let dataArr = arr.slice(endIndex, arr.length)
        this.readList.addData(pageNum, {
          text: dataArr.join("\n").replace(/^\n/, "")
        })
      }
      let itemRows = Math.ceil(item.length / rowNum);
      if (pageRow + itemRows > colNum) {
        let dataArr: string[] = arr.slice(endIndex, index)
        if (notSetData) {
          dataArr.unshift(notSetData)
          notSetData = ''
        }
        let nextColNum: number = pageRow + itemRows - colNum
        let thisColNum: number = itemRows - nextColNum
        dataArr.push(item.slice(0, thisColNum * rowNum))
        notSetData = item.slice(thisColNum * rowNum)
        this.readList.addData(pageNum, {
          text: dataArr.join("\n").replace(/^\n/, "")
        })
        pageRow = nextColNum
        nextColNum = 0
        endIndex = index + 1
        pageNum++
      } else if (pageRow + itemRows == colNum) {
        let dataArr = arr.slice(endIndex, index + 1)
        if (notSetData) {
          dataArr.unshift(notSetData)
          notSetData = ''
        }
        this.readList.addData(pageNum, {
          text: dataArr.join("\n").replace(/^\n/, "")
        })
        pageRow = 0
        endIndex = index + 1
        pageNum++
      } else {
        pageRow += itemRows
      }
    })
  }

  /**
   *   初始化状态栏安全距离
   */
  initTop() {
    window.getLastWindow(this.context).then((data: window.Window) => {
      this.windowClass = data
      // 设置导航栏，状态栏不可见
      data.setWindowSystemBarEnable([]);
      // 设置沉浸式全屏
      data.setWindowLayoutFullScreen(true)
        .then(() => {
          let avoidArea1: window.AvoidArea = data.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
          // 顶部状态栏高度
          this.statusBarHeight = px2vp(avoidArea1.topRect.height);
          this.screenHeight = px2vp(display.getDefaultDisplaySync().height) - this.statusBarHeight - 20
          this.initReadList()
        })
    });
  }

  /**
   *   获取阅读信息
   */
  getRead(sort?: number) {
    if (sort) {
      this.ReadInfo.sort = sort
    }
    readPageApi({ book_id: this.book_id, sort: this.ReadInfo.sort }).then((res: IReadInfo) => {
      this.ReadInfo.SetValue(res)
      this.showTool = false
    })
  }

  build() {
    Column() {
      Stack({ alignContent: Alignment.BottomStart }) {
        Column() {
          if (this.filpType == 0) {
            UpDown()
          } else {
            LeftRight()
          }
        }
        .onClick((event) => {
          this.readList;
          // 计算点击弹出工具条
          let width = display.getDefaultDisplaySync().width
          let height = display.getDefaultDisplaySync().height
          let x = vp2px(event.x)
          let y = vp2px(event.y)
          // 上一页
          if (this.filpType == 1 && x < 250) {
            if (this.swiperIndex == 0) {
              return promptAction.showToast({
                message: '第一页~',
              });
            }
            this.swiperIndex--

            return
          }
          // 下一页
          if (this.filpType == 1 && x > width - 250) {
            if (this.swiperIndex >= this.readList.getLength() - 1) {
              return promptAction.showToast({
                message: '最后一页~',
              });
            }
            this.swiperIndex++
            return
          }

          if (x > 250 && x < width - 250 && y > 400 && y < height - 500) {
            // 动画闭包内控制Image组件的出现和消失
            animateTo({ duration: 200 }, () => {
              this.showTool = true
            })
          }
        })
        .height('100%')

        // 工具条
        if (this.showTool) {
          Tool()
        }
      }
    }
    .padding({ top: this.statusBarHeight })
    .backgroundColor(THEME[this.ThemeColor].backgroundColor)
  }
}

