# Navigation页面跳转对象传递方案

### 介绍

本示例主要介绍在使用Navigation实现页面跳转时，如何在跳转页面得到转入页面传的类对象的function。

### 效果图预览

![](../../screenshots/device/pageJump.gif)

**使用说明**

1. 进入页面输入用户姓名、身份证号、座位号，点击下一步进入详情页面
2. 在详情页会获取到转入页面传过来的类对象信息，包括姓名、身份证号、座位号。
3. 点击提交，会调用传过来的类对象的function，在该function中弹出用户信息。

### 实现思路

Navigation页面跳转对象传递方案：

1. 使用Navigation的进行页面跳转。

2. 通过命令 npm install class-transformer --save 引入第三方插件。

3. 通过序列化类对象进行传参。

4. 反序列化解析参数后，通过第三方插件class-transformer的plainToClass方法转成类对象。

### 高性能知识点

**不涉及**

### 工程结构&模块类型

   ```
   pageJumpTransferFunction                   // har类型
   |---src\main\ets\components
   |   |---UserBookingInfo.ets                // 要传递的类对象
   |---src\main\ets\view
   |   |---PageJumpView.ets                   //  视图层-Navigation主页面
   |   |---Booking.ets                        //  视图层-第一个页面
   |   |---BookingDetail.ets                  //  视图层-要跳转的页面
   ```

### 模块依赖

1. 本模块依赖[class-transformer三方库](https://github.com/pleerock/class-transformer-demo)。
### 参考资料

[class-transformer三方库](https://github.com/pleerock/class-transformer-demo)
