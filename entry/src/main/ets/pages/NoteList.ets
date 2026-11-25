import { NoteWithPoem } from '../entity/Note';
import { NoteModel } from '../model/NoteModel';
import { Constant } from '../common/Constant';
import { EmptyView } from '../components/EmptyView';
import { ToastUtil } from '../common/ToastUtil';
import { router } from '@kit.ArkUI';
import { Logger } from '../common/Logger';

const TAG: string = 'NoteList';

@Component
struct NoteRow {
  @Prop item: NoteWithPoem = new NoteWithPoem();
  @Prop darkMode: boolean = false;
  onDelete: (item: NoteWithPoem) => void = () => {};

  build() {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(this.item.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text('✕ 删除')
          .fontSize(13)
          .fontColor('#F44336')
          .onClick(() => {
            this.onDelete(this.item);
          })
      }
      .width('100%')

      Row({ space: 8 }) {
        Text(this.item.dynasty)
          .fontSize(12)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .backgroundColor(this.darkMode ? '#2A2440' : '#EDE9F8')
          .borderRadius(4)
        Text(this.item.author)
          .fontSize(13)
          .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
      }
      .width('100%')

      Text(this.item.content)
        .fontSize(14)
        .fontColor(this.darkMode ? '#CCCCCC' : '#333333')
        .lineHeight(22)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      Text(this.formatTime(this.item.updatedAt))
        .fontSize(11)
        .fontColor('#999999')
        .width('100%')
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(14)
    .shadow({ radius: 4, color: '#0D000000', offsetY: 2 })
    .onClick(() => {
      const params: Record<string, number | string> = {};
      params[Constant.PARAM_POEM_ID] = this.item.poemId;
      router.pushUrl({ url: Constant.ROUTE_POEM_DETAIL, params: params });
    })
  }

  formatTime(timestamp: number): string {
    const d: Date = new Date(timestamp);
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')} ${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
  }
}

@Entry
@Component
struct NoteList {
  @State items: NoteWithPoem[] = [];
  @State loading: boolean = true;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async aboutToAppear(): Promise<void> {
    await this.load();
  }

  async load(): Promise<void> {
    this.loading = true;
    try {
      this.items = await NoteModel.listAll();
    } catch (e) {
      Logger.error(TAG, `load failed: ${JSON.stringify(e)}`);
    }
    this.loading = false;
  }

  async deleteOne(item: NoteWithPoem): Promise<void> {
    try {
      await NoteModel.remove(item.id);
      await this.load();
      ToastUtil.show('笔记已删除', 1500);
    } catch (e) {
      Logger.error(TAG, `delete failed: ${JSON.stringify(e)}`);
      ToastUtil.show('删除失败', 1500);
    }
  }

  build() {
    Column({ space: 0 }) {
      Row({ space: 12 }) {
        Text('‹')
          .fontSize(22)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            router.back();
          })
        Text('我的笔记')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        Text(`共 ${this.items.length} 条`)
          .fontSize(13)
          .fontColor('#999999')
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (this.loading) {
        Row() {
          LoadingProgress()
            .width(36)
            .height(36)
            .color('#5D4F92')
        }
        .width('100%')
        .padding({ top: 60 })
      } else if (this.items.length === 0) {
        EmptyView({
          title: '还没有笔记',
          subtitle: '在诗词详情页添加笔记吧',
          icon: '✍',
          actionText: '去逛逛',
          onAction: () => {
            router.pushUrl({ url: Constant.ROUTE_POEM_LIST });
          }
        })
      } else {
        List({ space: 12 }) {
          ForEach(this.items, (item: NoteWithPoem) => {
            ListItem() {
              NoteRow({
                item: item,
                darkMode: this.darkMode,
                onDelete: (it: NoteWithPoem) => {
                  this.deleteOne(it);
                }
              })
            }
          }, (item: NoteWithPoem) => `${item.id}_${item.updatedAt}`)
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 16 })
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.darkMode ? '#121212' : '#F5F5F5')
  }

  onPageShow(): void {
    this.load();
  }
}