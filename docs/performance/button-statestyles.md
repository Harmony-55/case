## Button组件stateStyles属性颜色过浅问题解决方法
### 简介
飞书应用需要在Arkui基础组件基础上进一步封装来实现他们自己的UX效果，在使用Button组件实现stateStyles disable状态下按钮背景颜色为红色时，实际显示颜色较设置颜色不一致。
代码示例如下：
```js
@Component
struct ButtonShow {
  @State isShow: boolean = true
  text = "button"
  build() {
    Button(this.text, { type: ButtonType.Normal })
      .enabled(this.isShow)
      .backgroundColor('#00CE83')
      .stateStyles({
        disabled: {
          .backgroundColor('#FF0000')
        },
        pressed: {
          .backgroundColor(Color.Black)
        }
      })
  }
}
```

### 原因分析
Button组件当前的UX规格是会默认叠加0.4的透明度，会导致与实际设置颜色不符

### 最佳实践
使用Column代替原生Button来实现自定义Button的效果，参考代码如下：
```js
@Component
struct ButtonShow {
  @State isShow: boolean = true
  text = "button"
  build() {
    Column()
      .enabled(this.isShow)
      .backgroundColor('#00CE83')
      .stateStyles({
        disabled: {
          .backgroundColor('#FF0000')
        },
        pressed: {
          .backgroundColor(Color.Black)
        }
      })
  }
}
```