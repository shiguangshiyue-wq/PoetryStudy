import { router, LengthMetrics } from '@kit.ArkUI';
import { Poem } from '../entity/Poem';
import { SearchHistory } from '../entity/SearchHistory';
import { PoemModel } from '../model/PoemModel';
import { SearchHistoryModel } from '../model/SearchHistoryModel';
import { Constant } from '../common/Constant';
import { PoemCard } from '../components/PoemCard';
import { EmptyView } from '../components/EmptyView';
import { CollectModel } from '../model/CollectModel';
import { Logger } from '../common/Logger';

const TAG: string = 'SearchPage';

@Entry
@Component
struct SearchPage {
  @State keyword: string = '';
  @State results: Poem[] = [];
  @State history: SearchHistory[] = [];
  @State collectedIds: number[] = [];
  @State submittedKeyword: string = '';
  @State loading: boolean = false;
  @State suggestions: Poem[] = [];
  @State matchedHistory: SearchHistory[] = [];
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as Record<string, Object> | undefined;
    if (params !== undefined && params !== null) {
      const kw = params[Constant.PARAM_KEYWORD] as string;
      if (kw !== undefined && kw !== null && kw.length > 0) {
        this.keyword = kw;
        await this.doSearch();
      }
    }
    this.history = await SearchHistoryModel.listRecent(20);
    this.collectedIds = await CollectModel.getAllPoemIds();
  }

  async doSearch(): Promise<void> {
    const kw: string = this.keyword.trim();
    this.keyword = kw;
    if (kw.length === 0) {
      this.submittedKeyword = '';
      this.results = [];
      return;
    }
    this.loading = true;
    this.submittedKeyword = kw;
    try {
      this.results = await PoemModel.search(kw);
      await SearchHistoryModel.add(kw);
      this.history = await SearchHistoryModel.listRecent(20);
      Logger.info(TAG, `search "${kw}" -> ${this.results.length} results`);
    } catch (e) {
      Logger.error(TAG, `search failed: ${JSON.stringify(e)}`);
    }
    this.loading = false;
  }

  async updateSuggestions(kw: string): Promise<void> {
    const k: string = kw.trim();
    if (k.length === 0) {
      this.suggestions = [];
      this.matchedHistory = [];
      return;
    }
    this.matchedHistory = this.history
      .filter((h: SearchHistory) => h.keyword !== k && h.keyword.indexOf(k) >= 0)
      .slice(0, 6);
    try {
      const list: Poem[] = await PoemModel.search(k);
      this.suggestions = list.slice(0, 10);
    } catch (e) {
      Logger.error(TAG, `suggest failed: ${JSON.stringify(e)}`);
    }
  }

  async useHistory(item: SearchHistory): Promise<void> {
    this.keyword = item.keyword;
    await this.doSearch();
  }

  async removeHistory(item: SearchHistory): Promise<void> {
    await SearchHistoryModel.remove(item.id);
    this.history = await SearchHistoryModel.listRecent(20);
  }

  async clearHistory(): Promise<void> {
    await SearchHistoryModel.clearAll();
    this.history = [];
  }

  clearInput(): void {
    this.keyword = '';
    this.submittedKeyword = '';
    this.results = [];
    this.suggestions = [];
    this.matchedHistory = [];
  }

  build() {
    Column({ space: 0 }) {
      Row({ space: 10 }) {
        Text('‹')
          .fontSize(22)
          .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            router.back();
          })
        Row({ space: 8 }) {
          Text('🔍')
            .fontSize(15)
          TextInput({ text: this.keyword, placeholder: '搜索诗名 / 作者 / 内容' })
            .fontSize(14)
            .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
            .placeholderColor(this.darkMode ? '#888888' : '#999999')
            .layoutWeight(1)
            .height(38)
            .backgroundColor(this.darkMode ? '#2A2A2A' : '#F0F0F0')
            .borderRadius(19)
            .padding({ left: 8, right: 8 })
            .defaultFocus(true)
            .onChange((value: string) => {
              this.keyword = value;
              this.updateSuggestions(value);
            })
            .onSubmit(() => {
              this.doSearch();
            })
          if (this.keyword.length > 0) {
            Text('✕')
              .fontSize(14)
              .fontColor('#999999')
              .onClick(() => {
                this.clearInput();
              })
          }
        }
        .layoutWeight(1)
        .height(40)
        .backgroundColor(this.darkMode ? '#2A2A2A' : '#F0F0F0')
        .borderRadius(20)
        .padding({ left: 12, right: 12 })

        Text('搜索')
          .fontSize(14)
          .fontColor(Color.White)
          .padding({ left: 14, right: 14, top: 8, bottom: 8 })
          .backgroundColor('#5D4F92')
          .borderRadius(16)
          .onClick(() => {
            this.doSearch();
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (this.keyword.trim().length === 0) {
        if (this.history.length > 0) {
          this.HistoryBuilder()
          Column({ space: 6 }) {
            Text('点击历史关键词可快速再次搜索')
              .fontSize(12)
              .fontColor('#AAAAAA')
          }
          .width('100%')
          .padding({ left: 16, top: 12 })
        } else {
          EmptyView({
            title: '输入关键词开始搜索',
            subtitle: '支持按诗名、作者、诗句内容模糊检索',
            icon: '🔍'
          }).width('100%')
          .padding({ top: 120 })
        }
      } else if (this.submittedKeyword !== this.keyword.trim()) {
        this.SuggestionBuilder()
      } else if (this.loading) {
        Row() {
          LoadingProgress()
            .width(36)
            .height(36)
            .color('#5D4F92')
        }
        .width('100%')
        .padding({ top: 60 })
      } else if (this.results.length === 0) {
        EmptyView({
          title: `未找到与「${this.keyword}」相关的诗词`,
          subtitle: '换个关键词试试吧',
          icon: '🔍'
        }).width('100%')
        .padding({ top: 80 })
      } else {
        Column({ space: 8 }) {
          Text(`找到 ${this.results.length} 条结果`)
            .fontSize(13)
            .fontColor('#999999')
            .width('100%')
            .padding({ left: 4 })
        }
        .width('100%')
        .padding({ left: 14, right: 14, bottom: 4 })

        List({ space: 12 }) {
          ForEach(this.results, (p: Poem, idx: number) => {
            ListItem() {
              PoemCard({
                poem: p,
                collected: this.collectedIds.indexOf(p.id) >= 0,
                showIndex: idx + 1
              })
            }
          }, (p: Poem) => `sr_${p.id}_${p.title}`)
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ left: 14, right: 14, bottom: 14 })
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.darkMode ? '#121212' : '#F5F5F5')
    
  }

  onPageShow(): void {
    CollectModel.getAllPoemIds().then((ids: number[]) => {
      this.collectedIds = ids;
    });
  }

  @Builder
  HistoryBuilder() {
    Column({ space: 8 }) {
      Row() {
        Text('搜索历史')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        Text('清空')
          .fontSize(12)
          .fontColor('#F44336')
          .onClick(() => {
            this.clearHistory();
          })
      }
      .width('100%')

      Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
        ForEach(this.history, (h: SearchHistory) => {
          Row({ space: 6 }) {
            Text(h.keyword)
              .fontSize(13)
              .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
              .onClick(() => {
                this.useHistory(h);
              })
            Text('✕')
              .fontSize(11)
              .fontColor('#999999')
              .onClick(() => {
                this.removeHistory(h);
              })
          }
          .padding({ left: 12, right: 10, top: 7, bottom: 7 })
          .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
          .borderRadius(16)
          .border({ width: 1, color: this.darkMode ? '#333333' : '#E5E5E5' })
        }, (h: SearchHistory) => `hist_${h.id}_${h.keyword}`)
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 4, bottom: 8 })
    .border({ width: { bottom: 1 }, color: this.darkMode ? '#333333' : '#E5E5E5' })
  }

  @Builder
  SuggestionBuilder() {
    Column({ space: 0 }) {
      Text('匹配提示')
        .fontSize(12)
        .fontColor('#999999')
        .width('100%')
        .padding({ left: 16, top: 6, bottom: 8 })

      if (this.matchedHistory.length > 0) {
        Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
          ForEach(this.matchedHistory, (h: SearchHistory) => {
            Row({ space: 4 }) {
              Text('🕘')
                .fontSize(11)
              Text(h.keyword)
                .fontSize(13)
                .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
            }
            .padding({ left: 10, right: 12, top: 6, bottom: 6 })
            .backgroundColor(this.darkMode ? '#2A2440' : '#F0EDF7')
            .borderRadius(14)
            .onClick(() => {
              this.keyword = h.keyword;
              this.doSearch();
            })
          }, (h: SearchHistory) => `sug_hist_${h.id}_${h.keyword}`)
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 10 })
      }

      if (this.suggestions.length > 0) {
        List({ space: 0 }) {
          ForEach(this.suggestions, (p: Poem) => {
            ListItem() {
              Row({ space: 10 }) {
                Text('🔍')
                  .fontSize(14)
                Column({ space: 3 }) {
                  Row({ space: 8 }) {
                    Text(p.title)
                      .fontSize(15)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
                    Text(`${p.dynasty} · ${p.author}`)
                      .fontSize(12)
                      .fontColor('#888888')
                  }
                  Text(p.content.split('\n')[0])
                    .fontSize(12)
                    .fontColor('#AAAAAA')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 10, bottom: 10 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.keyword = p.title;
                this.doSearch();
              })
            }
          }, (p: Poem) => `sug_poem_${p.id}`)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .divider({ strokeWidth: 0.5, color: this.darkMode ? '#333333' : '#EEEEEE', startMargin: 16, endMargin: 16 })
      } else if (this.matchedHistory.length === 0) {
        Text('没有匹配的诗词，按回车直接搜索')
          .fontSize(13)
          .fontColor('#AAAAAA')
          .width('100%')
          .padding({ left: 16, top: 40 })
      }
    }
    .width('100%')
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
  }
}