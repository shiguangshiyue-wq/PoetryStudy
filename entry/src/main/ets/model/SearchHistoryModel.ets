import { relationalStore } from '@kit.ArkData';
import { DatabaseHelper } from './DatabaseHelper';
import { SearchHistory } from '../entity/SearchHistory';
import { Constant } from '../common/Constant';

export class SearchHistoryModel {
  private static getStore(): relationalStore.RdbStore {
    const s: relationalStore.RdbStore | null = DatabaseHelper.getInstance().getStore();
    if (s === null) {
      throw new Error('RDB not initialized');
    }
    return s;
  }

  static async add(keyword: string): Promise<void> {
    const kw: string = keyword.trim();
    if (kw.length === 0) {
      return;
    }
    await SearchHistoryModel.getStore().executeSql(
      'DELETE FROM search_history WHERE keyword = ?', [kw]);
    const values: relationalStore.ValuesBucket = {
      'keyword': kw,
      'created_at': Date.now()
    };
    await SearchHistoryModel.getStore().insert(Constant.TABLE_SEARCH_HISTORY, values);
  }

  static async remove(id: number): Promise<void> {
    await SearchHistoryModel.getStore().executeSql(
      'DELETE FROM search_history WHERE id = ?', [`${id}`]);
  }

  static async removeByKeyword(keyword: string): Promise<void> {
    await SearchHistoryModel.getStore().executeSql(
      'DELETE FROM search_history WHERE keyword = ?', [keyword]);
  }

  static async clearAll(): Promise<void> {
    await SearchHistoryModel.getStore().executeSql('DELETE FROM search_history');
  }

  static async listRecent(limit: number = 20): Promise<SearchHistory[]> {
    const rs: relationalStore.ResultSet = await SearchHistoryModel.getStore().querySql(
      'SELECT id, keyword, created_at FROM search_history ORDER BY created_at DESC LIMIT ?',
      [`${limit}`]);
    const out: SearchHistory[] = [];
    while (rs.goToNextRow()) {
      const h: SearchHistory = new SearchHistory();
      h.id = rs.getLong(rs.getColumnIndex('id'));
      h.keyword = rs.getString(rs.getColumnIndex('keyword'));
      h.createdAt = rs.getLong(rs.getColumnIndex('created_at'));
      out.push(h);
    }
    rs.close();
    return out;
  }
}
