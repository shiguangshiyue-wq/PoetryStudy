/**
 * 测验结果数据中转类
 * 用于在 QuizPage 和 QuizResult 之间传递数据
 */
export class QuizDataHolder {
  static score: number = 0;
  static total: number = 0;
  static questionCount: number = 0;
  static recordId: number = 0;
  static wrongIdsStr: string = '';
  // 预计算的值，避免 QuizResult 再做计算
  static rateValue: number = 0;
  static gradeText: string = '';
  static gradeColor: string = '#4CAF50';
  static correctCount: number = 0;
}