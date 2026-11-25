import { Poem } from '../entity/Poem';
import { Note } from '../entity/Note';
import { PoemModel } from '../model/PoemModel';
import { CollectModel } from '../model/CollectModel';
import { NoteModel } from '../model/NoteModel';
import { Constant } from '../common/Constant';
import { NoteItem } from '../components/NoteItem';
import { ToastUtil } from '../common/ToastUtil';
import { EmptyView } from '../components/EmptyView';
import { Logger } from '../common/Logger';
import { router } from '@kit.ArkUI';

const TAG: string = 'PoemDetail';

@Entry
@Component
struct PoemDetail {
  @State poem: Poem | null = null;
  @State notes: Note[] = [];
  @State collected: boolean = false;
  @State showEditor: boolean = false;
  @State editingNoteId: number = 0;
  @State editorContent: string = '';
  @State loading: boolean = true;
  @StorageLink(Constant.STORAGE_DARK_MODE) darkMode: boolean = false;
  private poemId: number = 0;

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined && params !== null) {
      this.poemId = Number(params[Constant.PARAM_POEM_ID] !== undefined && params[Constant.PARAM_POEM_ID] !== null ? params[Constant.PARAM_POEM_ID] : 0);
    }
    await this.load();
  }

  async load(): Promise<void> {
    this.loading = true;
    try {
      this.poem = await PoemModel.getById(this.poemId);
      this.notes = await NoteModel.getByPoem(this.poemId);
      this.collected = await CollectModel.isCollected(this.poemId);
    } catch (e) {
      Logger.error(TAG, `load failed: ${JSON.stringify(e)}`);
    }
    this.loading = false;
  }

  async toggleCollect(): Promise<void> {
    const nowCollected: boolean = await CollectModel.toggle(this.poemId);
    this.collected = nowCollected;
    ToastUtil.show(nowCollected ? '已加入收藏' : '已取消收藏', 1500);
  }

  openAddNote(): void {
    this.editingNoteId = 0;
    this.editorContent = '';
    this.showEditor = true;
  }

  openEditNote(note: Note): void {
    this.editingNoteId = note.id;
    this.editorContent = note.content;
    this.showEditor = true;
  }

  async saveNote(): Promise<void> {
    const content: string = this.editorContent.trim();
    if (content.length === 0) {
      ToastUtil.show('笔记内容不能为空', 1500);
      return;
    }
    try {
      if (this.editingNoteId > 0) {
        await NoteModel.update(this.editingNoteId, content);
        ToastUtil.show('笔记已更新', 1500);
      } else {
        await NoteModel.add(this.poemId, content);
        ToastUtil.show('笔记已添加', 1500);
      }
      this.showEditor = false;
      this.notes = await NoteModel.getByPoem(this.poemId);
    } catch (e) {
      Logger.error(TAG, `saveNote failed: ${JSON.stringify(e)}`);
      ToastUtil.show('保存失败', 1500);
    }
  }

  async deleteNote(note: Note): Promise<void> {
    await NoteModel.remove(note.id);
    this.notes = await NoteModel.getByPoem(this.poemId);
    ToastUtil.show('笔记已删除', 1500);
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
        Text('诗词详情')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        Text(this.collected ? '★ 已收藏' : '☆ 收藏')
          .fontSize(15)
          .fontColor(this.collected ? '#FF9800' : '#999999')
          .onClick(() => {
            this.toggleCollect();
          })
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
        .padding({ top: 80 })
      } else if (this.poem === null) {
        EmptyView({ title: '诗词不存在', subtitle: '可能已被删除' })
      } else {
        Scroll() {
          Column({ space: 20 }) {
            // ====== 原文（居中） ======
            Column({ space: 8 }) {
              Text(this.poem ? this.poem.title : '')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
                .width('100%')
                .textAlign(TextAlign.Center)
              Row({ space: 10 }) {
                Text(this.poem ? this.poem.dynasty : '')
                  .fontSize(13)
                  .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
                  .padding({ left: 10, right: 10, top: 3, bottom: 3 })
                  .backgroundColor(this.darkMode ? '#2A2440' : '#EDE9F8')
                  .borderRadius(4)
                Text(this.poem ? this.poem.author : '')
                  .fontSize(14)
                  .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
              }
              .justifyContent(FlexAlign.Center)
              .width('100%')

              Text(this.poem ? this.poem.content : '')
                .fontSize(17)
                .fontColor(this.darkMode ? '#EEEEEE' : '#1A1A1A')
                .lineHeight(34)
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding(20)
                .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
                .borderRadius(12)
            }
            .width('100%')

            // ====== 注释（左对齐） ======
            Column({ space: 10 }) {
              Text('注 释')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
                .width('100%')
              Text(this.poem ? this.poem.notes : '本诗暂无注释')
                .fontSize(15)
                .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
                .lineHeight(28)
                .width('100%')
            }
            .width('100%')
            .padding(18)
            .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
            .borderRadius(12)
            .alignItems(HorizontalAlign.Start)

            // ====== 译文（左对齐） ======
            Column({ space: 10 }) {
              Text('译 文')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.darkMode ? '#B39DDB' : '#5D4F92')
                .width('100%')
              Text(this.poem ? this.poem.translation : '本诗暂无译文')
                .fontSize(15)
                .fontColor(this.darkMode ? '#DDDDDD' : '#333333')
                .lineHeight(28)
                .width('100%')
            }
            .width('100%')
            .padding(18)
            .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
            .borderRadius(12)
            .alignItems(HorizontalAlign.Start)

            // ====== 笔记（左对齐） ======
            this.NoteSectionBuilder()
          }
          .width('100%')
          .padding({ left: 14, right: 14, bottom: 24 })
        }
        .layoutWeight(1)
        .width('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.darkMode ? '#121212' : '#F5F5F5')
    .bindContentCover(this.showEditor, this.EditorBuilder, { modalTransition: ModalTransition.NONE })
    
  }

  @Builder
  NoteSectionBuilder() {
    Column({ space: 12 }) {
      Row() {
        Text(`我的笔记（${this.notes.length}）`)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        Button('+ 新增笔记')
          .fontSize(13)
          .height(32)
          .backgroundColor('#5D4F92')
          .onClick(() => {
            this.openAddNote();
          })
      }
      .width('100%')

      if (this.notes.length === 0) {
        EmptyView({
          title: '还没有笔记',
          subtitle: '点击右上角添加第一条笔记吧',
          icon: '✍'
        })
      } else {
        ForEach(this.notes, (n: Note) => {
          NoteItem({
            note: n,
            onEdit: (note: Note) => {
              this.openEditNote(note);
            },
            onDelete: (note: Note) => {
              this.deleteNote(note);
            }
          })
        }, (n: Note) => `${n.id}_${n.updatedAt}`)
      }
    }
    .width('100%')
  }

  @Builder
  EditorBuilder() {
    Column({ space: 14 }) {
      Row() {
        Text(this.editingNoteId > 0 ? '编辑笔记' : '新增笔记')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
          .layoutWeight(1)
        Text('✕')
          .fontSize(20)
          .fontColor('#999999')
          .onClick(() => {
            this.showEditor = false;
          })
      }
      .width('100%')

      TextArea({ text: this.editorContent, placeholder: '写下你的感悟、赏析或摘抄…' })
        .fontSize(15)
        .fontColor(this.darkMode ? '#FFFFFF' : '#1A1A1A')
        .placeholderColor(this.darkMode ? '#888888' : '#999999')
        .height(180)
        .backgroundColor(this.darkMode ? '#2A2A2A' : '#F7F7F7')
        .borderRadius(10)
        .padding(12)
        .onChange((value: string) => {
          this.editorContent = value;
        })

      Row({ space: 12 }) {
        Button('取消')
          .fontSize(15)
          .height(44)
          .backgroundColor(this.darkMode ? '#333333' : '#EEEEEE')
          .fontColor(this.darkMode ? '#CCCCCC' : '#666666')
          .layoutWeight(1)
          .onClick(() => {
            this.showEditor = false;
          })
        Button('保存')
          .fontSize(15)
          .height(44)
          .backgroundColor('#5D4F92')
          .layoutWeight(1)
          .onClick(() => {
            this.saveNote();
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.darkMode ? '#1E1E1E' : Color.White)
    .borderRadius({ topLeft: 20, topRight: 20 })
    .shadow({ radius: 16, color: '#33000000', offsetY: -4 })
  }
}