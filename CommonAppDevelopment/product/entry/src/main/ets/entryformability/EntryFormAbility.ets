import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit';
import { Configuration, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { http } from '@kit.NetworkKit';


const TAG: string = 'EntryFormAbility';
// cases仓README文件地址
const URL: string = 'https://gitee.com/harmonyos-cases/cases/raw/master/README.md';
const DOMAIN_NUMBER: number = 0xFF00;

// 自定义卡片对象格式
interface CASES {
  name: string,
  url: string,
  describe: string,
  img: string
}

export default class EntryFormAbility extends FormExtensionAbility {
  private detail:CASES[] = []; // 卡片对象集合

  onAddForm(want: Want): formBindingData.FormBindingData {
    hilog.info(DOMAIN_NUMBER, TAG, '[EntryFormAbility] onAddForm');
    hilog.info(DOMAIN_NUMBER, TAG, want.parameters?.[formInfo.FormParam.NAME_KEY] as string);
    // 使用方创建卡片时触发，提供方需要返回卡片数据绑定类
    let obj: Record<string, string> = {
      'title': 'titleOnAddForm'
    };
    let formData: formBindingData.FormBindingData = formBindingData.createFormBindingData(obj);
    return formData;
  }
  // 网络获取README数据并利用formProvider.updateForm更新到卡片
  async getData(formId: string) {
    let detail: CASES[] = [];
    let httpRequest = http.createHttp();
    let webData: http.HttpResponse = await httpRequest.request(URL);
    if (webData?.responseCode == http.ResponseCode.OK) {
      try {
        detail = this.formatData(webData.result.toString());
        hilog.info(DOMAIN_NUMBER, TAG, '[EntryFormAbility] onFormEvent' + 'webData.result:' + webData.result);
        if(JSON.stringify(this.detail) === JSON.stringify(detail)) {
          return;
        }
        this.detail = detail;
        class FormDataClass {
          detail: CASES[] = detail;
        }
        let formData = new FormDataClass();
        let formInfo = formBindingData.createFormBindingData(formData);
        await formProvider.updateForm(formId, formInfo);
        hilog.info(DOMAIN_NUMBER, TAG, '%{public}s', 'FormAbility updateForm success.');
      } catch (error) {
        hilog.error(DOMAIN_NUMBER, TAG, `FormAbility updateForm failed: ${JSON.stringify(error)}`);
      }
    } else {
      hilog.error(DOMAIN_NUMBER, TAG, `ArkTSCard download task failed`);
      let param: Record<string, string> = {
        'text': '刷新失败'
      };
      let formInfo: formBindingData.FormBindingData = formBindingData.createFormBindingData(param);
      formProvider.updateForm(formId, formInfo);
    }
    httpRequest.destroy();
  }

  onCastToNormalForm(formId: string): void {
    // 使用方将临时卡片转换为常态卡片触发，提供方需要做相应的处理
    hilog.info(DOMAIN_NUMBER, TAG, '[EntryFormAbility] onCastToNormalForm');
  }

  async onUpdateForm(formId: string): Promise<void> {
    // 若卡片支持定时更新/定点更新/卡片使用方主动请求更新功能，则提供方需要重写该方法以支持数据更新
    hilog.info(DOMAIN_NUMBER, TAG, '[EntryFormAbility] onUpdateForm');
    this.getData(formId);
  }

  onChangeFormVisibility(newStatus: Record<string, number>): void {
    // 使用方发起可见或者不可见通知触发，提供方需要做相应的处理，仅系统应用生效
    hilog.info(DOMAIN_NUMBER, TAG, '[EntryFormAbility] onChangeFormVisibility');
  }
  // 案例字符串格式化
  formatData(data: string) {
    let result: CASES[] = [];
    if (data.indexOf('**下面是详细的案例列表：**') > -1) {
      let casesArray: string[] = data.split('**下面是详细的案例列表：**')[1].split('####');
      for (let i = 1; i < 6; i++) {
        const cases: CASES = {
          name: this.nameFormat(casesArray[i]),
          url: this.urlFormat(casesArray[i]),
          describe: this.introduceFormat(casesArray[i]),
          img: this.imageFormat(casesArray[i])
        }
        result.push(cases);
      }
    }
    return result;
  }
  // 案例字符串格式化
  imageFormat(casesTexts: string): string {
    let casesText: string = casesTexts;
    let reg1 = /<img\s+[^>]*>/i;
    let reg2 = /\/base\/media\/[^.]*/;
    const matches1 = casesText.match(reg1);
    const matches2 = matches1?.[0].match(reg2);
    casesText = matches2?.[0].replace(/\/base\/media\//, '') || '';
    return casesText;
  }
  // 案例字符串格式化
  nameFormat(casesText: string): string {
    const part1: string[] = casesText.split('.');
    if(part1.length > 1) {
      const part2: string[] = part1[1].split('（');
      const part3: string[] = part1[1].split('(');
      if (part2.length > 1) {
        return part2[0].trim();
      } else if (part3.length > 1) {
        return part3[0].trim();
      }
    }
    return '';
  }
  // 案例字符串格式化
  introduceFormat(casesTexts: string): string {
    let casesText: string = casesTexts;
    let reg1 = /\[([^\]]*)]\(([^)]*)\)/g;
    let reg2 = /<img\s+[^>]*>/gi;
    const matches1 = casesText.matchAll(reg1);
    for (const match1 of matches1) {
      casesText = casesText.replace(match1[0], match1[1]);
    }
    const matches2 = casesText.matchAll(reg2);
    for (const match2 of matches2) {
      casesText = casesText.replace(match2[0], '');
    }
    casesText = casesText.replace(/\s+/g, '').replace('详细说明文档', '');
    return casesText;
  }
  // 案例字符串格式化
  urlFormat(casesText: string): string {
    const part1: string[] = casesText.split('CommonAppDevelopment/feature/');
    const part2: string[] = part1[1].split('/');
    if (part2.length > 1) {
      return part2[0].trim();
    }
    return '';
  }

  async onFormEvent(formId: string, message: string): Promise<void> {
    this.getData(formId);
  }

  onRemoveForm(formId: string): void {
    // 删除卡片实例数据
    hilog.info(DOMAIN_NUMBER, TAG, '[EntryFormAbility] onRemoveForm');
    // 删除之前持久化的卡片实例数据
    // 此接口请根据实际情况实现，具体请参考：FormExtAbility Stage模型卡片实例
  }

  onConfigurationUpdate(config: Configuration) {
    // 当前formExtensionAbility存活时更新系统配置信息时触发的回调。
    // 需注意：formExtensionAbility创建后10秒内无操作将会被清理。
    hilog.info(DOMAIN_NUMBER, TAG, '[EntryFormAbility] onConfigurationUpdate:' + JSON.stringify(config));
  }

  onAcquireFormState(want: Want) {
    // 卡片提供方接收查询卡片状态通知接口，默认返回卡片初始状态。
    return formInfo.FormState.READY;
  }
}
