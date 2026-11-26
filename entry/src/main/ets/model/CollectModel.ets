import { relationalStore } from '@kit.ArkData';
import { DatabaseHelper } from './DatabaseHelper';
import { Collect, CollectWithPoem } from '../entity/Collect';
import { Constant } from '../common/Constant';

export class CollectModel {
  private static getStore(): relationalStore.RdbStore {
    const s: relationalStore.RdbStore | null = DatabaseHelper.getInstance().getStore();
    if (s === null) {
      throw new Error('RDB not initialized');
    }
    return s;
  }

  static async isCollected(poemId: number): Promise<boolean> {
    const rs: relationalStore.ResultSet = await CollectModel.getStore().querySql(
      'SELECT id FROM collect WHERE poem_id = ?', [`${poemId}`]);
    const exists: boolean = rs.goToFirstRow();
    rs.close();
    return exists;
  }

  static async add(poemId: number): Promise<boolean> {
    const values: relationalStore.ValuesBucket = {
      'poem_id': poemId,
      'created_at': Date.now()
    };
    const rowId: number = await CollectModel.getStore().insert(
      Constant.TABLE_COLLECT, values, relationalStore.ConflictResolution.ON_CONFLICT_IGNORE);
    return rowId > 0;
  }

  static async remove(poemId: number): Promise<void> {
    await CollectModel.getStore().executeSql(
      'DELETE FROM collect WHERE poem_id = ?', [`${poemId}`]);
  }

  static async toggle(poemId: number): Promise<boolean> {
    if (await CollectModel.isCollected(poemId)) {
      await CollectModel.remove(poemId);
      return false;
    }
    await CollectModel.add(poemId);
    return true;
  }

  static async listAll(): Promise<CollectWithPoem[]> {
    const sql: string = `SELECT c.id, c.poem_id, c.created_at, p.title, p.author, p.dynasty, p.content
      FROM collect c JOIN poem p ON c.poem_id = p.id ORDER BY c.created_at DESC`;
    const rs: relationalStore.ResultSet = await CollectModel.getStore().querySql(sql);
    const out: CollectWithPoem[] = [];
    while (rs.goToNextRow()) {
      const item: CollectWithPoem = new CollectWithPoem();
      item.id = rs.getLong(rs.getColumnIndex('id'));
      item.poemId = rs.getLong(rs.getColumnIndex('poem_id'));
      item.createdAt = rs.getLong(rs.getColumnIndex('created_at'));
      item.title = rs.getString(rs.getColumnIndex('title'));
      item.author = rs.getString(rs.getColumnIndex('author'));
      item.dynasty = rs.getString(rs.getColumnIndex('dynasty'));
      item.content = rs.getString(rs.getColumnIndex('content'));
      out.push(item);
    }
    rs.close();
    return out;
  }

  static async countAll(): Promise<number> {
    const rs: relationalStore.ResultSet = await CollectModel.getStore().querySql('SELECT COUNT(*) AS c FROM collect');
    let n: number = 0;
    if (rs.goToFirstRow()) {
      n = rs.getLong(rs.getColumnIndex('c'));
    }
    rs.close();
    return n;
  }

  static async getAllPoemIds(): Promise<number[]> {
    const rs: relationalStore.ResultSet = await CollectModel.getStore().querySql(
      'SELECT poem_id FROM collect');
    const out: number[] = [];
    while (rs.goToNextRow()) {
      out.push(rs.getLong(rs.getColumnIndex('poem_id')));
    }
    rs.close();
    return out;
  }
}
