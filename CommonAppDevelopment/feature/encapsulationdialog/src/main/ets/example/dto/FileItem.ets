/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

export class FileItem {
  name: string = '';
  type: FileType = FileType.UN_KNOWN;
  icon: Resource = $r("app.media.encapsulation_dialog_txt");

  constructor(name: string, type?: FileType) {
    if (type === undefined) {
      this.initOnlyName(name);
    } else {
      this.initByNameAndType(name, type);
    }
  }

  private initByNameAndType(name: string, type: FileType) {
    this.name = name;
    this.type = type;
    switch (type) {
      case FileType.TXT:
        this.icon = $r("app.media.encapsulation_dialog_txt");
        break;
      case FileType.WORD:
        this.icon = $r("app.media.encapsulation_dialog_word");
        break;
      case FileType.PPT:
        this.icon = $r("app.media.encapsulation_dialog_ppt");
        break;
      case FileType.EXCEL:
        this.icon = $r("app.media.encapsulation_dialog_excel");
        break;
      case FileType.PDF:
        this.icon = $r("app.media.encapsulation_dialog_pdf");
        break;
      default:
        this.icon = $r("app.media.encapsulation_dialog_txt");
        break;
    }
  }

  private initOnlyName(name: string) {
    let arr: string[] = name.split('.');
    switch (arr[arr.length - 1]) {
      case FileNameSuffix.TXT:
        this.type = FileType.TXT;
        this.icon = $r("app.media.encapsulation_dialog_txt");
        break;
      case FileNameSuffix.WORD:
        this.type = FileType.WORD;
        this.icon = $r("app.media.encapsulation_dialog_word");
        break;
      case FileNameSuffix.PDF:
        this.type = FileType.PDF;
        this.icon = $r("app.media.encapsulation_dialog_pdf");
        break;
      case FileNameSuffix.PPT:
        this.type = FileType.PPT;
        this.icon = $r("app.media.encapsulation_dialog_ppt");
        break;
      case FileNameSuffix.EXCEL:
        this.type = FileType.EXCEL;
        this.icon = $r("app.media.encapsulation_dialog_excel");
        break;
      default:
        this.type = FileType.UN_KNOWN;
        this.icon = $r("app.media.encapsulation_dialog_txt");
        break;
    }
    for (let i = 0; i < arr.length - 1; i++) {
      this.name += arr[i];
    }
  }
}

export enum FileType {
  UN_KNOWN = 'UN_KNOWN',
  PPT = 'PPT',
  PDF = 'PDF',
  WORD = 'Word',
  TXT = 'TXT',
  EXCEL = 'Excel'
}

enum FileNameSuffix {
  TXT = 'txt',
  WORD = 'doc',
  PDF = 'pdf',
  PPT = 'ppt',
  EXCEL = 'xls'
}