import { router } from '@kit.ArkUI';
import { Poem } from '../entity/Poem';
import { Constant } from '../common/Constant';

@Component
export struct PoemCard {
  @Prop poem: Poem = new Poem();
  @Prop collected: boolean = false;
  @Prop showIndex: number = 0;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  build() {
    Column({ space: 6 }) {
      Row({ space: 8 }) {
        if (this.showIndex > 0) {
          Text(`${this.showIndex}`)
            .fontSize(12)
            .fontColor(Color.White)
            .width(20)
            .height(20)
            .textAlign(TextAlign.Center)
            .borderRadius(10)
            .backgroundColor('#5D4F92')
        }
        Text(this.poem.title)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        if (this.collected) {
          Text('★')
            .fontSize(16)
            .fontColor('#FF9800')
        }
      }
      .width('100%')

      Row({ space: 8 }) {
        Text(this.poem.dynasty)
          .fontSize(12)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .backgroundColor(this.darkMode ? '#2A2440' : '#EDE9F8')
          .borderRadius(4)
        Text(this.poem.author)
          .fontSize(13)
          .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
      }
      .width('100%')

      Text(this.extractPreview())
        .fontSize(14)
        .fontColor(this.darkMode ? '#AAAAAA' : '#666666')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .lineHeight(22)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#0D000000', offsetY: 2 })
    .onClick(() => {
      const params: Record<string, number | string> = {};
      params[Constant.PARAM_POEM_ID] = this.poem.id;
      params[Constant.PARAM_FROM] = Constant.ROUTE_POEM_LIST;
      router.pushUrl({ url: Constant.ROUTE_POEM_DETAIL, params: params });
    })
  }

  private extractPreview(): string {
    return this.poem.content.replace(/\n/g, ' ');
  }
}
