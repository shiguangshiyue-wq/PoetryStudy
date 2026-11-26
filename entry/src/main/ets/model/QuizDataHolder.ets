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

  // 及格线与配色统一在这里，QuizPage / QuizResult / QuizReview 共用同一套阈值
  static gradeTextOf(rate: number): string {
    if (rate >= 90) {
      return '优秀 🎉';
    }
    if (rate >= 80) {
      return '良好 👍';
    }
    if (rate >= 60) {
      return '及格 💪';
    }
    return '继续加油 📚';
  }

  static gradeColorOf(rate: number): string {
    if (rate >= 80) {
      return '#4CAF50';
    }
    if (rate >= 60) {
      return '#FF9800';
    }
    return '#F44336';
  }
}