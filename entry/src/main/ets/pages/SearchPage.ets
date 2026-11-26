import { router, LengthMetrics } from '@kit.ArkUI';
import { Poem } from '../entity/Poem';
import { SearchHistory } from '../entity/SearchHistory';
import { PoemModel } from '../model/PoemModel';
import { SearchHistoryModel } from '../model/SearchHistoryModel';
import { Constant } from '../common/Constant';
import { PoemCard } from '../components/PoemCard';
import { EmptyView } from '../components/EmptyView';
import { BackButton } from '../components/BackButton';
import { Theme } from '../common/Theme';
import { CollectModel } from '../model/CollectModel';
import { Logger } from '../common/Logger';
import { ErrorHandler } from '../common/ErrorHandler';

import { ArrayDataSource } from '../common/ArrayDataSource';

const TAG: string = 'SearchPage';

@Entry
@Component
struct SearchPage {
  private resultSource: ArrayDataSource<Poem> = new ArrayDataSource<Poem>();
  @State keyword: string = '';
  @State history: SearchHistory[] = [];
  @State collectedIds: number[] = [];
  @State submittedKeyword: string = '';
  @State loading: boolean = false;
  @State suggestions: Poem[] = [];
  @State matchedHistory: SearchHistory[] = [];
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;
  private suggestTimer: number = -1;
  private suggestSeq: number = 0;
  private searchSeq: number = 0;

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
    this.cancelSuggestions();
    const kw: string = this.keyword.trim();
    this.keyword = kw;
    if (kw.length === 0) {
      this.searchSeq++;
      this.loading = false;
      this.submittedKeyword = '';
      this.resultSource.clear();
      return;
    }
    // 序号守卫：快速连续搜索时，旧请求的结果不允许覆盖新关键词
    const seq: number = ++this.searchSeq;
    this.loading = true;
    this.submittedKeyword = kw;
    try {
      const list: Poem[] = await PoemModel.search(kw);
      if (seq !== this.searchSeq) {
        return;
      }
      this.resultSource.setData(list);
      await SearchHistoryModel.add(kw);
      if (seq !== this.searchSeq) {
        return;
      }
      this.history = await SearchHistoryModel.listRecent(20);
      Logger.info(TAG, `search "${kw}" -> ${list.length} results`);
    } catch (e) {
      if (seq === this.searchSeq) {
        ErrorHandler.handle(TAG, 'search', e, '搜索失败，请重试');
      }
    }
    if (seq === this.searchSeq) {
      this.loading = false;
    }
  }

  scheduleSuggestions(kw: string): void {
    const k: string = kw.trim();
    if (k.length === 0) {
      this.cancelSuggestions();
      this.suggestions = [];
      this.matchedHistory = [];
      return;
    }
    if (this.suggestTimer >= 0) {
      clearTimeout(this.suggestTimer);
    }
    const seq: number = ++this.suggestSeq;
    this.suggestTimer = setTimeout(() => {
      this.suggestTimer = -1;
      this.updateSuggestions(k, seq);
    }, 250);
  }

  private cancelSuggestions(): void {
    if (this.suggestTimer >= 0) {
      clearTimeout(this.suggestTimer);
      this.suggestTimer = -1;
    }
    this.suggestSeq++;
  }

  async updateSuggestions(kw: string, seq: number): Promise<void> {
    const k: string = kw.trim();
    if (seq !== this.suggestSeq) {
      return;
    }
    this.matchedHistory = this.history
      .filter((h: SearchHistory) => h.keyword !== k && h.keyword.indexOf(k) >= 0)
      .slice(0, 6);
    try {
      const list: Poem[] = await PoemModel.search(k, 10);
      if (seq !== this.suggestSeq) {
        return;
      }
      this.suggestions = list;
    } catch (e) {
      ErrorHandler.log(TAG, 'suggest', e);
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
    this.cancelSuggestions();
    this.keyword = '';
    this.submittedKeyword = '';
    this.resultSource.clear();
    this.suggestions = [];
    this.matchedHistory = [];
  }

  build() {
    Column({ space: 0 }) {
      Row({ space: 10 }) {
        BackButton()
        Row({ space: 8 }) {
          Text('🔍')
            .fontSize(15)
          TextInput({ text: this.keyword, placeholder: $r('app.string.search_placeholder') })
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
              this.scheduleSuggestions(value);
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

        Text($r('app.string.search_action'))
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
      } else if (this.resultSource.totalCount() === 0) {
        EmptyView({
          title: `未找到与「${this.keyword}」相关的诗词`,
          subtitle: '换个关键词试试吧',
          icon: '🔍'
        }).width('100%')
        .padding({ top: 80 })
      } else {
        Column({ space: 8 }) {
          Text(`找到 ${this.resultSource.totalCount()} 条结果`)
            .fontSize(13)
            .fontColor('#999999')
            .width('100%')
            .padding({ left: 4 })
        }
        .width('100%')
        .padding({ left: 14, right: 14, bottom: 4 })

        List({ space: 12 }) {
          LazyForEach(this.resultSource, (p: Poem, idx: number) => {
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
    .backgroundColor(Theme.pageBg(this.darkMode))
    
  }

  onPageShow(): void {
    CollectModel.getAllPoemIds().then((ids: number[]) => {
      this.collectedIds = ids;
    });
  }

  aboutToDisappear(): void {
    this.cancelSuggestions();
    this.searchSeq++;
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