import { relationalStore } from '@kit.ArkData';
import { DatabaseHelper } from './DatabaseHelper';
import { Note, NoteWithPoem } from '../entity/Note';
import { Constant } from '../common/Constant';

export class NoteModel {
  private static getStore(): relationalStore.RdbStore {
    const s: relationalStore.RdbStore | null = DatabaseHelper.getInstance().getStore();
    if (s === null) {
      throw new Error('RDB not initialized');
    }
    return s;
  }

  static async add(poemId: number, content: string): Promise<number> {
    const values: relationalStore.ValuesBucket = {
      'poem_id': poemId,
      'content': content.trim(),
      'updated_at': Date.now()
    };
    const rowId: number = await NoteModel.getStore().insert(Constant.TABLE_POEM_NOTE, values);
    return rowId;
  }

  static async update(id: number, content: string): Promise<void> {
    const values: relationalStore.ValuesBucket = {
      'content': content.trim(),
      'updated_at': Date.now()
    };
    const predicates: relationalStore.RdbPredicates =
      new relationalStore.RdbPredicates(Constant.TABLE_POEM_NOTE);
    predicates.equalTo('id', `${id}`);
    await NoteModel.getStore().update(values, predicates);
  }

  static async remove(id: number): Promise<void> {
    await NoteModel.getStore().executeSql(
      'DELETE FROM poem_note WHERE id = ?', [`${id}`]);
  }

  static async removeByPoem(poemId: number): Promise<void> {
    await NoteModel.getStore().executeSql(
      'DELETE FROM poem_note WHERE poem_id = ?', [`${poemId}`]);
  }

  static async getByPoem(poemId: number): Promise<Note[]> {
    const rs: relationalStore.ResultSet = await NoteModel.getStore().querySql(
      'SELECT id, poem_id, content, updated_at FROM poem_note WHERE poem_id = ? ORDER BY updated_at DESC',
      [`${poemId}`]);
    const out: Note[] = [];
    while (rs.goToNextRow()) {
      const n: Note = new Note();
      n.id = rs.getLong(rs.getColumnIndex('id'));
      n.poemId = rs.getLong(rs.getColumnIndex('poem_id'));
      n.content = rs.getString(rs.getColumnIndex('content'));
      n.updatedAt = rs.getLong(rs.getColumnIndex('updated_at'));
      out.push(n);
    }
    rs.close();
    return out;
  }

  static async getById(id: number): Promise<Note | null> {
    const rs: relationalStore.ResultSet = await NoteModel.getStore().querySql(
      'SELECT id, poem_id, content, updated_at FROM poem_note WHERE id = ?', [`${id}`]);
    let result: Note | null = null;
    if (rs.goToFirstRow()) {
      const n: Note = new Note();
      n.id = rs.getLong(rs.getColumnIndex('id'));
      n.poemId = rs.getLong(rs.getColumnIndex('poem_id'));
      n.content = rs.getString(rs.getColumnIndex('content'));
      n.updatedAt = rs.getLong(rs.getColumnIndex('updated_at'));
      result = n;
    }
    rs.close();
    return result;
  }

  static async countAll(): Promise<number> {
    const rs: relationalStore.ResultSet = await NoteModel.getStore().querySql(
      'SELECT COUNT(*) AS c FROM poem_note');
    let n: number = 0;
    if (rs.goToFirstRow()) {
      n = rs.getLong(rs.getColumnIndex('c'));
    }
    rs.close();
    return n;
  }

  static async listAll(): Promise<NoteWithPoem[]> {
    const sql: string = `SELECT n.id, n.poem_id, n.content, n.updated_at,
      p.title, p.author, p.dynasty
      FROM poem_note n JOIN poem p ON n.poem_id = p.id ORDER BY n.updated_at DESC`;
    const rs: relationalStore.ResultSet = await NoteModel.getStore().querySql(sql);
    const out: NoteWithPoem[] = [];
    while (rs.goToNextRow()) {
      const item: NoteWithPoem = new NoteWithPoem();
      item.id = rs.getLong(rs.getColumnIndex('id'));
      item.poemId = rs.getLong(rs.getColumnIndex('poem_id'));
      item.content = rs.getString(rs.getColumnIndex('content'));
      item.updatedAt = rs.getLong(rs.getColumnIndex('updated_at'));
      item.title = rs.getString(rs.getColumnIndex('title'));
      item.author = rs.getString(rs.getColumnIndex('author'));
      item.dynasty = rs.getString(rs.getColumnIndex('dynasty'));
      out.push(item);
    }
    rs.close();
    return out;
  }
}
