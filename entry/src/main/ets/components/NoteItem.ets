import { Note } from '../entity/Note';
import { DateUtil } from '../common/DateUtil';
import { Constant } from '../common/Constant';

@Component
export struct NoteItem {
  @Prop note: Note = new Note();
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;
  onEdit: (note: Note) => void = () => {};
  onDelete: (note: Note) => void = () => {};

  build() {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(DateUtil.formatDateTime(this.note.updatedAt))
          .fontSize(12)
          .fontColor('#999999')
          .layoutWeight(1)
        Text('编辑')
          .fontSize(13)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          .onClick(() => {
            this.onEdit(this.note);
          })
        Text('删除')
          .fontSize(13)
          .fontColor('#F44336')
          .onClick(() => {
            this.onDelete(this.note);
          })
      }
      .width('100%')

      Text(this.note.content)
        .fontSize(14)
        .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
        .lineHeight(22)
        .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.darkMode ? '#252525' : '#FAFAFA')
    .borderRadius(10)
    .border({ width: 1, color: this.darkMode ? '#333333' : '#EEEEEE' })
  }
}
