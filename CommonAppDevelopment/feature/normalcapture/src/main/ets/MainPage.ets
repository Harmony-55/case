import media from '@ohos.multimedia.media';
import { BusinessError } from '@ohos.base';
import fs from '@ohos.file.fs';
import common from '@ohos.app.ability.common';
import { Scale } from '@kit.ArkUI';
import { FaultLogger } from '@kit.PerformanceAnalysisKit';
import abilityAccessCtrl, { Permissions } from '@ohos.abilityAccessCtrl';

export class AudioRecorderDemo {
  private avRecorder: media.AVRecorder | undefined = undefined;
  public  amto: number = 0;
  public time: number = 0;
  private avProfile: media.AVRecorderProfile = {
    audioBitrate: 100000, // 音频比特率
    audioChannels: 2, // 音频声道数
    audioCodec: media.CodecMimeType.AUDIO_AAC, // 音频编码格式，当前只支持aac
    audioSampleRate: 48000, // 音频采样率
    fileFormat: media.ContainerFormatType.CFT_MPEG_4A, // 封装格式，当前只支持m4a
  };
  private avConfig: media.AVRecorderConfig = {
    audioSourceType: media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC, // 音频输入源，这里设置为麦克风
    profile: this.avProfile,
    url: 'fd://35', // 参考应用文件访问与管理开发示例新建并读写一个文件
  };

  // 注册audioRecorder回调函数
  setAudioRecorderCallback() {
    if (this.avRecorder != undefined) {
      // 状态机变化回调函数
      this.avRecorder.on('stateChange', (state: media.AVRecorderState, reason: media.StateChangeReason) => {
        console.log(`AudioRecorder current state is ${state}`);
      })
      // 错误上报回调函数
      this.avRecorder.on('error', (err: BusinessError) => {
        console.error(`AudioRecorder failed, code is ${err.code}, message is ${err.message}`);
      })
    }
  }

  // 开始录制对应的流程
  async startRecordingProcess() {
    if (this.avRecorder != undefined) {
      await this.avRecorder.release();
      this.avRecorder = undefined;
    }
    // 1.创建录制实例
    this.avRecorder = await media.createAVRecorder();
    this.setAudioRecorderCallback();
    // 2.获取录制文件fd赋予avConfig里的url；参考FilePicker文档
    let context = getContext(this)
    let path = context.filesDir
    let filepath = path + '01.mp3'

    let file = fs.openSync(filepath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE)
    let fdNumber = file.fd
    this.avConfig.url = 'fd://' + fdNumber
    // 3.配置录制参数完成准备工作
    await this.avRecorder.prepare(this.avConfig);
    // 4.开始录制
    await this.avRecorder.start();
    // 获取最大振幅
    let maxAmplitude = setInterval(() => {
      this.time++;
      this.avRecorder!.getAudioCapturerMaxAmplitude((err: BusinessError, amplitude: number) => {
        maxAmplitude = amplitude;
        if (err == null) {
          if (maxAmplitude > 0 && maxAmplitude < 1000) {
            this.amto = 1.5;
          }
          if (maxAmplitude > 1000 && maxAmplitude < 5000) {
            this.amto = 2;
          }
          if (maxAmplitude > 5000 && maxAmplitude < 10000) {
            this.amto = 3;
          }
          if (maxAmplitude > 10000 && maxAmplitude < 15000) {
            this.amto = 4;
          }
          if (maxAmplitude > 15000) {
            this.amto = 5;
          }
        } else {
          this.amto = 1
        }
      })
    }, 100)
  }

  // 暂停录制对应的流程
  async pauseRecordingProcess() {
    if (this.avRecorder != undefined && this.avRecorder.state === 'started') { // 仅在started状态下调用pause为合理状态切换
      await this.avRecorder.pause();
    }
  }

  // 恢复录制对应的流程
  async resumeRecordingProcess() {
    if (this.avRecorder != undefined && this.avRecorder.state === 'paused') { // 仅在paused状态下调用resume为合理状态切换
      await this.avRecorder.resume();
    }
  }

  // 停止录制对应的流程
  async stopRecordingProcess() {
    if (this.avRecorder != undefined) {
      // 1. 停止录制
      if (this.avRecorder.state === 'started'
        || this.avRecorder.state === 'paused') { // 仅在started或者paused状态下调用stop为合理状态切换
        await this.avRecorder.stop();
      }
      // 2.重置
      await this.avRecorder.reset();
      // 3.释放录制实例
      await this.avRecorder.release();
      this.avRecorder = undefined;
      // 4.关闭录制文件fd
    }
  }

  // 一个完整的【开始录制-暂停录制-恢复录制-停止录制】示例
  async audioRecorderDemo() {
    await this.startRecordingProcess(); // 开始录制
    // 用户此处可以自行设置录制时长，例如通过设置休眠阻止代码执行
    await this.pauseRecordingProcess(); //暂停录制
    await this.resumeRecordingProcess(); // 恢复录制
    await this.stopRecordingProcess(); // 停止录制
  }
}

export class AVPlayerDemo {
  private count: number = 0;
  private isSeek: boolean = true; // 用于区分模式是否支持seek操作
  private fileSize: number = -1;
  private fd: number = 0;
  // 注册avplayer回调函数
  setAVPlayerCallback(avPlayer: media.AVPlayer) {
    // seek操作结果回调函数
    avPlayer.on('seekDone', (seekDoneTime: number) => {
      console.info(`AVPlayer seek succeeded, seek time is ${seekDoneTime}`);
    })
    // error回调监听函数,当avPlayer在操作过程中出现错误时调用 reset接口触发重置流程
    avPlayer.on('error', (err: BusinessError) => {
      console.error(`Invoke avPlayer failed, code is ${err.code}, message is ${err.message}`);
      avPlayer.reset(); // 调用reset重置资源，触发idle状态
    })
    // 状态机变化回调函数
    avPlayer.on('stateChange', async (state: string, reason: media.StateChangeReason) => {
      switch (state) {
        case 'idle': // 成功调用reset接口后触发该状态机上报
          console.info('AVPlayer state idle called.');
          avPlayer.release(); // 调用release接口销毁实例对象
          break;
        case 'initialized': // avplayer 设置播放源后触发该状态上报
          console.info('AVPlayer state initialized called.');
          avPlayer.prepare();
          break;
        case 'prepared': // prepare调用成功后上报该状态机
          console.info('AVPlayer state prepared called.');
          avPlayer.play(); // 调用播放接口开始播放
          break;
        case 'playing': // play成功调用后触发该状态机上报
          console.info('AVPlayer state playing called.');
          this.count++;
          break;
        case 'paused': // pause成功调用后触发该状态机上报
          console.info('AVPlayer state paused called.');
          avPlayer.play(); // 再次播放接口开始播放
          break;
        case 'completed': // 播放结束后触发该状态机上报
          console.info('AVPlayer state completed called.');
          avPlayer.stop(); //调用播放结束接口
          break;
        case 'stopped': // stop接口成功调用后触发该状态机上报
          console.info('AVPlayer state stopped called.');
          avPlayer.reset(); // 调用reset接口初始化avplayer状态
          break;
        case 'released':
          console.info('AVPlayer state released called.');
          break;
        default:
          console.info('AVPlayer state unknown called.');
          break;
      }
    })
  }

  // 以下demo为使用fs文件系统打开沙箱地址获取媒体文件地址并通过url属性进行播放示例
  async avPlayerUrlDemo() {
    // 创建avPlayer实例对象
    let avPlayer: media.AVPlayer = await media.createAVPlayer();
    // 创建状态机变化回调函数
    this.setAVPlayerCallback(avPlayer);
    let fdPath = 'fd://';
    // 通过UIAbilityContext获取沙箱地址filesDir，以Stage模型为例
    let context = getContext(this) as common.UIAbilityContext;
    let pathDir = context.filesDir;
    let path = pathDir + '/01.mp3';
    // 打开相应的资源文件地址获取fd，并为url赋值触发initialized状态机上报
    let file = await fs.open(path);
    fdPath = fdPath + '' + file.fd;
    this.isSeek = true; // 支持seek操作
    avPlayer.url = fdPath;
  }

  // 以下demo为使用资源管理接口获取打包在HAP内的媒体资源文件并通过fdSrc属性进行播放示例
  async avPlayerFdSrcDemo() {
    // 创建avPlayer实例对象
    let avPlayer: media.AVPlayer = await media.createAVPlayer();
    // 创建状态机变化回调函数
    this.setAVPlayerCallback(avPlayer);
    // 通过UIAbilityContext的resourceManager成员的getRawFd接口获取媒体资源播放地址
    // 返回类型为{fd,offset,length},fd为HAP包fd地址，offset为媒体资源偏移量，length为播放长度
    let context = getContext(this) as common.UIAbilityContext;
    let fileDescriptor = await context.resourceManager.getRawFd('01.mp3');
    let avFileDescriptor: media.AVFileDescriptor =
      { fd: fileDescriptor.fd, offset: fileDescriptor.offset, length: fileDescriptor.length };
    this.isSeek = true; // 支持seek操作
    // 为fdSrc赋值触发initialized状态机上报
    avPlayer.fdSrc = avFileDescriptor;
  }

  // 以下demo为使用fs文件系统打开沙箱地址获取媒体文件地址并通过dataSrc属性进行播放(seek模式)示例
  async avPlayerDataSrcSeekDemo() {
    // 创建avPlayer实例对象
    let avPlayer: media.AVPlayer = await media.createAVPlayer();
    // 创建状态机变化回调函数
    this.setAVPlayerCallback(avPlayer);
    // dataSrc播放模式的的播放源地址，当播放为Seek模式时fileSize为播放文件的具体大小，下面会对fileSize赋值
    let src: media.AVDataSrcDescriptor = {
      fileSize: -1,
      callback: (buf: ArrayBuffer, length: number, pos: number | undefined) => {
        let num = 0;
        if (buf == undefined || length == undefined || pos == undefined) {
          return -1;
        }
        num = fs.readSync(this.fd, buf, { offset: pos, length: length });
        if (num > 0 && (this.fileSize >= pos)) {
          return num;
        }
        return -1;
      }
    }
    let context = getContext(this) as common.UIAbilityContext;
    // 通过UIAbilityContext获取沙箱地址filesDir，以Stage模型为例
    let pathDir = context.filesDir;
    let path = pathDir  + '/01.mp3';
    await fs.open(path).then((file: fs.File) => {
      this.fd = file.fd;
    })
    // 获取播放文件的大小
    this.fileSize = fs.statSync(path).size;
    src.fileSize = this.fileSize;
    this.isSeek = true; // 支持seek操作
    avPlayer.dataSrc = src;
  }

  // 以下demo为使用fs文件系统打开沙箱地址获取媒体文件地址并通过dataSrc属性进行播放(No seek模式)示例
  async avPlayerDataSrcNoSeekDemo() {
    // 创建avPlayer实例对象
    let avPlayer: media.AVPlayer = await media.createAVPlayer();
    // 创建状态机变化回调函数
    this.setAVPlayerCallback(avPlayer);
    let context = getContext(this) as common.UIAbilityContext;
    let src: media.AVDataSrcDescriptor = {
      fileSize: -1,
      callback: (buf: ArrayBuffer, length: number) => {
        let num = 0;
        if (buf == undefined || length == undefined) {
          return -1;
        }
        num = fs.readSync(this.fd, buf);
        if (num > 0) {
          return num;
        }
        return -1;
      }
    }
    // 通过UIAbilityContext获取沙箱地址filesDir，以Stage模型为例
    let pathDir = context.filesDir;
    let path = pathDir  + '/01.mp3';
    await fs.open(path).then((file: fs.File) => {
      this.fd = file.fd;
    })
    this.isSeek = false; // 不支持seek操作
    avPlayer.dataSrc = src;
  }

  // 以下demo为通过url设置网络地址来实现播放直播码流的demo
  async avPlayerLiveDemo() {
    // 创建avPlayer实例对象
    let avPlayer: media.AVPlayer = await media.createAVPlayer();
    // 创建状态机变化回调函数
    this.setAVPlayerCallback(avPlayer);
    this.isSeek = false; // 不支持seek操作
    avPlayer.url = 'http://xxx.xxx.xxx.xxx:xx/xx/index.m3u8';
  }
}

const permissions: Array<Permissions> = ['ohos.permission.MICROPHONE'];
function reqPermissionsFromUser(permissions: Array<Permissions>, context: common.UIAbilityContext): void {
  let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
  atManager.requestPermissionsFromUser(context, permissions).then((data)=> {
    let granStatus: Array<number> = data.authResults;
    let length: number = granStatus.length;
    for (let i = 0; i < length; i++) {
      if (granStatus[i] === 0) {

      } else {
        return;
      }
    }
  })
}


@Component
struct ButtonWithWaterRipples {
  @Link isListening: boolean; // 控制组件状态 true：开启水波纹 false：停止水波纹
  @StorageLink('PropA') storageLink1: boolean = false
  @Link immediatelyOpacity: number; // 立刻触发动画的Stack初始透明度
  @Link immediatelyScale: Scale; // 立刻触发动画的Stack初始缩放度
  private readonly BUTTON_SIZE: number = 120; // 按钮大小
  private readonly BUTTON_CLICK_SCALE: number = 0.8; // 按钮点击时缩放比例


  @Styles
  ripplesStyle() {
    .width(this.BUTTON_SIZE * this.BUTTON_CLICK_SCALE)
    .height(this.BUTTON_SIZE * this.BUTTON_CLICK_SCALE)
    .borderRadius(this.BUTTON_SIZE * this.BUTTON_CLICK_SCALE / 2)
    .backgroundColor(Color.White)
  }

  build() {
    /**
     * 创建两个Stack组件，用来展示扩大的水波纹动画，然后在下面创建一个Button组件，作为按钮，修改isListening的值。
     * 当isListening为true时，两个Stack分别以200延迟，生成透明度0.8->0和扩大1->6倍半径的动画。
     * 当isListening为false时，设置duration为0动画打断扩散的特效。
     * 在Button按钮
     */
    Stack() {
      Stack()
        .ripplesStyle()
        .opacity(this.immediatelyOpacity)
        .scale(this.immediatelyScale)

      Button() {
        Image($r("app.media.icon"))
          .width(50)
          .fillColor(Color.White)
      }
      .clickEffect({ level: ClickEffectLevel.HEAVY, scale: this.BUTTON_CLICK_SCALE })
      .backgroundColor($r("app.color.music_icon"))
      .type(ButtonType.Circle)
      .width(this.BUTTON_SIZE)
      .height(this.BUTTON_SIZE)
      .zIndex(1)
      .onClick(() => {
        this.isListening = !this.isListening;
        if (this.isListening) {
          /** TODO: 知识点：新建两个动画，分别修改两个Stack的属性，设置延迟200ms，展示为两个连续的涟漪，iterations设置为-1表示无限重复
           * 高性能知识点：建议使用系统提供的动画接口，如果使用自定义动画，在动画曲线计算过程很容易引起UI线程高负载。
           * 参考《减少动画丢帧》文章
           * https://docs.openharmony.cn/pages/v4.0/zh-cn/application-dev/performance/reduce-animation-frame-loss.md/
           **/
        } else {
          // TODO: 知识点：用一个持续时间为0的闭包函数修改变量去打断动画
        }
      })
    }
  }
}

@Preview
@Entry
@Component
struct GestureGroupExample{
  @State immediatelyScale: Scale = {x: 0, y: 0}
  @State immediatelyOpacity: number = 0; // 初始透明度
  @LocalStorageLink('PropA') storageLink1: boolean = false;
  @State isListening: boolean = false;
  @State count: number = 0;
  @State flag: number = 0;
  @State flag1: number = 0;
  @State flag2: number = 0;

  private  readonly  ANIMATION_DURATION: number = 1000;
  AVrecord = new AudioRecorderDemo()
  AVplaer = new AVPlayerDemo()

  aboutToAppear(){
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    reqPermissionsFromUser(permissions, context);
  }

  build() {
    Column() {


      Text('取消').opacity(this.flag).fontSize(15).height(50)
      Row() {
        Image($r('app.media.icon')).width(24).height(24)
        Text(this.AVrecord.time.toString()).fontSize(12).fontColor('#182431').opacity(0.6).fontWeight(400)

        Image($r('app.media.icon')).width(24).height(24).onClick( () => {
          this.AVplaer.avPlayerUrlDemo()
        })
      }
      .opacity(this.flag2)
      .justifyContent(FlexAlign.End)
      .height(24)
      .width('100%')
      .borderWidth(1)
      .backgroundColor('#ababba')
      .borderRadius(24)
      .margin({ top: 12})

      Column() {
        Stack(){
          Row(){
            Path().commands("M -250 350 q 150 -300 300 0")
              .stroke(Color.Black)
              .fill('#ffffff')
              .strokeWidth(3)
            Path().commands("M 0 650  q 150 300 300 0")
              .stroke(Color.Black)
              .fill('#ffffff')
              .strokeWidth(3)
            Path().commands("M 0 350 q 150 -300 300 0")
              .stroke(Color.Black)
              .fill('#ffffff')
              .strokeWidth(3)
          }
          Row(){
            Path().commands("M -150 350 q 150 -300 300 0")
              .stroke(Color.Blue)
              .fillOpacity(0)
              .strokeWidth(3)
            Path().commands("M 0 650  q 150 300 300 0")
              .stroke(Color.Blue)
              .fillOpacity(0)
              .strokeWidth(3)
            Path().commands("M 0 350 q 150 -300 300 0")
              .stroke(Color.Blue)
              .fillOpacity(0)
              .strokeWidth(3)
          }
        }
        // ButtonWithWaterRipples({isListening: this.isListening, immediatelyOpacity: this.immediatelyOpacity, immediatelyScale: this.immediatelyScale})

        Button('按住说话')
          .gesture(
            GestureGroup(GestureMode.Sequence,
              LongPressGesture()
                .onAction( () => {
                  this.flag2 = 0
                  this.isListening = !this.isListening;
                  this.flag = 1;
                  this.AVrecord.startRecordingProcess()

                  this.count = setInterval( () => {
                    if (this.isListening) {
                      animateTo({ duration: this.ANIMATION_DURATION, iterations: -1, curve: Curve.EaseInOut }, () => {
                        this.immediatelyOpacity = 1;
                        this.immediatelyScale = { x: this.AVrecord.amto, y: this.AVrecord.amto };
                      })
                    }
                  }, 1000)
                })
                .onActionEnd( () => {
                  clearInterval(this.count)
                  this.flag2 = 1
                  this.AVrecord.stopRecordingProcess()
                }),
              PanGesture()
                .onActionStart( () => {
                })
                .onActionEnd( () => {
                  this.isListening = false
                  animateTo({ duration: 0 }, () => {
                    this.immediatelyOpacity = 0.8;
                    this.immediatelyScale = { x: 0, y: 0 };
                  })
                  this.flag = 0
                  this.flag2 = 0
                  this.AVrecord.stopRecordingProcess()
                })

            )
              .onCancel(() => {
                this.isListening = false
                animateTo({ duration: 0 }, () => {
                  this.immediatelyOpacity = 0.8;
                  this.immediatelyScale = { x: 0, y: 0 };
                })
                this.flag = 0
                this.flag2 = 1
                this.AVrecord.startRecordingProcess()
              })
          )
      }
      .justifyContent(FlexAlign.End)
      .width('100%')
      .padding(90)
      .margin(20)
    }
    .backgroundColor('#ffffff')
    .justifyContent(FlexAlign.End)
    .width('100%')
    .height('100%')
  }
}