import dataPreferences from '@ohos.data.preferences';
import { BusinessError } from '@ohos.base';
import { common } from '@kit.AbilityKit';
import { promptAction, ShowDialogSuccessResponse } from '@kit.ArkUI';

const MYSTORE = 'myStore' // Preferences实例名称
const STARTUP = 'startup' // 写入与读取数据的key值
const CHANGE = 'change' //事件类型，固定为change

@Component
export struct SideslipInterceptExample {
  controller: TextAreaController = new TextAreaController();
  @State text: string = '';
  @State context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  onBackPress() {
    promptAction.showDialog({
      message: $r('app.string.edit_prompt'),
      alignment: DialogAlignment.Center,
      buttons: [
        {
          text: $r('app.string.unsave_edit'),
          color: $r('app.color.button_text_color')
        },
        {
          text: $r('app.string.save_edit'),
          color: $r('app.color.button_text_color')
        }
      ]
    }).then((data: ShowDialogSuccessResponse) => {
      // 操作菜单的响应结果,选中按钮在buttons数组中的索引，从0开始,第二个索引为1
      // 点击不保存按钮，不保存编辑退出应用
      if (data.index === 0) {
        this.context.terminateSelf()
      }
      // 点击保存按钮，保存编辑退出应用
      if (data.index === 1) {
        let preferences: dataPreferences.Preferences | null = null;
        dataPreferences.getPreferences(this.context, MYSTORE, (err: BusinessError, val: dataPreferences.Preferences) => {
          preferences = val;
          // 订阅数据变更需要指定observer作为回调方法
          let observer = (key: string) => {
          }
          preferences.on(CHANGE, observer);
          // 将数据写入到preferences实例中
          preferences.put(STARTUP, this.text, (err: BusinessError) => {
            // 数据持久化
            if (preferences !== null) {
              preferences.flush((err: BusinessError) => {
                if (err) {
                  return;
                }
              })
            }
          })
        })
        this.context.terminateSelf()
      }
    }).catch((err: object) => {
      return err
    })
    return true;
  }

  aboutToAppear() {
    let preferences: dataPreferences.Preferences | null = null;
    dataPreferences.getPreferences(this.context, MYSTORE, (err: BusinessError, val: dataPreferences.Preferences) => {
      preferences = val;
      // 读取数据并同步到text
      const value: dataPreferences.ValueType = preferences.getSync(STARTUP, this.text);
      this.text = value.toString()
    })
  }

  build() {
    Column() {
      TextArea({
        text: this.text,
        placeholder: 'input your word...',
        controller: this.controller
      })
        .width($r('app.integer.text_area_width'))
        .height($r('app.integer.text_area_height'))
        .margin($r('app.integer.text_area_margin'))
        .fontSize($r('app.integer.text_area_font_size'))
        .onChange((value: string) => {
          this.text = value
        })
    }
    .justifyContent(FlexAlign.Start)
    .width('100%')
    .height('100%')
  }
}