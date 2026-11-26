import { CollectWithPoem } from '../entity/Collect';
import { CollectModel } from '../model/CollectModel';
import { Constant } from '../common/Constant';
import { EmptyView } from '../components/EmptyView';
import { PageHeader } from '../components/PageHeader';
import { ToastUtil } from '../common/ToastUtil';
import { router } from '@kit.ArkUI';
import { ArrayDataSource } from '../common/ArrayDataSource';
import { ErrorHandler } from '../common/ErrorHandler';
import { Theme } from '../common/Theme';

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
  private itemSource: ArrayDataSource<CollectWithPoem> = new ArrayDataSource<CollectWithPoem>();
  @State loading: boolean = true;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async load(): Promise<void> {
    this.loading = true;
    try {
      this.itemSource.setData(await CollectModel.listAll());
    } catch (e) {
      ErrorHandler.handle(TAG, 'load', e, '加载收藏失败');
    }
    this.loading = false;
  }

  async removeOne(item: CollectWithPoem): Promise<void> {
    try {
      await CollectModel.remove(item.poemId);
      await this.load();
      ToastUtil.show('已取消收藏', 1500);
    } catch (e) {
      ErrorHandler.handle(TAG, 'removeCollect', e, '取消收藏失败');
    }
  }

  build() {
    Column({ space: 0 }) {
      PageHeader({
        title: $r('app.string.page_collect'),
        rightText: `共 ${this.itemSource.totalCount()} 首`,
        hasRight: true,
        rightFontSize: 13,
        rightColor: '#999999'
      })

      if (this.loading) {
        Row() {
          LoadingProgress()
            .width(36)
            .height(36)
            .color('#5D4F92')
        }
        .width('100%')
        .padding({ top: 60 })
      } else if (this.itemSource.totalCount() === 0) {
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
          LazyForEach(this.itemSource, (item: CollectWithPoem) => {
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
    .backgroundColor(Theme.pageBg(this.darkMode))
    
  }

  onPageShow(): void {
    this.load();
  }
}