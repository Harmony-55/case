export interface listObj {
  index: number;
  header: string | Resource;
  comp: ESObject;
};

export class MyDataSource implements IDataSource {
  private list: listObj[] = []

  constructor(list: listObj[]) {
    this.list = list
  }

  totalCount(): number {
    return this.list.length
  }

  getData(index: number): listObj {
    return this.list[index]
  }

  registerDataChangeListener(listener: DataChangeListener): void {
  }

  unregisterDataChangeListener() {
  }
}