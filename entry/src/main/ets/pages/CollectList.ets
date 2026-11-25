import { CollectWithPoem } from '../entity/Collect';
import { CollectModel } from '../model/CollectModel';
import { Constant } from '../common/Constant';
import { EmptyView } from '../components/EmptyView';
import { ToastUtil } from '../common/ToastUtil';
import { router } from '@kit.ArkUI';
import { Logger } from '../common/Logger';

const TAG: string = 'CollectList';

@Component
struct CollectRow {
  @Prop item: CollectWithPoem = new CollectWithPoem();
  @Prop darkMode: boolean = false;
  onRemove: (item: CollectWithPoem) => void = () => {};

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
        Text('✕ 取消')
          .fontSize(13)
          .fontColor('#F44336')
          .onClick(() => {
            this.onRemove(this.item);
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

      Text(this.item.content.replace(/\n/g, ' '))
        .fontSize(14)
        .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
        .lineHeight(22)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(14)
    .shadow({ radius: 4, color: '#0D000000', offsetY: 2 })
    .onClick(() => {
      const params: Record<string, number | string> = {};
      params[Constant.PARAM_POEM_ID] = this.item.poemId;
      params[Constant.PARAM_FROM] = Constant.ROUTE_COLLECT_LIST;
      router.pushUrl({ url: Constant.ROUTE_POEM_DETAIL, params: params });
    })
  }
}

@Entry
@Component
struct CollectList {
  @State items: CollectWithPoem[] = [];
  @State loading: boolean = true;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async aboutToAppear(): Promise<void> {
    await this.load();
  }

  async load(): Promise<void> {
    this.loading = true;
    try {
      this.items = await CollectModel.listAll();
    } catch (e) {
      Logger.error(TAG, `load failed: ${JSON.stringify(e)}`);
    }
    this.loading = false;
  }

  async removeOne(item: CollectWithPoem): Promise<void> {
    await CollectModel.remove(item.poemId);
    await this.load();
    ToastUtil.show('已取消收藏', 1500);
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
        Text('我的收藏')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        Text(`共 ${this.items.length} 首`)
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
          title: '还没有收藏',
          subtitle: '去诗词详情页点亮 ★ 收藏喜欢的诗词吧',
          icon: '⭐',
          actionText: '去逛逛',
          onAction: () => {
            router.pushUrl({ url: Constant.ROUTE_POEM_LIST });
          }
        })
      } else {
        List({ space: 12 }) {
          ForEach(this.items, (item: CollectWithPoem) => {
            ListItem() {
              CollectRow({
                item: item,
                darkMode: this.darkMode,
                onRemove: (it: CollectWithPoem) => {
                  this.removeOne(it);
                }
              })
            }
          }, (item: CollectWithPoem) => `${item.id}_${item.poemId}_${item.createdAt}`)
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