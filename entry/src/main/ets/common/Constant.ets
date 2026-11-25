export class Constant {
  static readonly DB_NAME: string = 'poem_study.db';
  static readonly DB_VERSION: number = 1;

  static readonly TABLE_POEM: string = 'poem';
  static readonly TABLE_COLLECT: string = 'collect';
  static readonly TABLE_CHECKIN: string = 'checkin';
  static readonly TABLE_POEM_NOTE: string = 'poem_note';
  static readonly TABLE_QUIZ_RECORD: string = 'quiz_record';
  static readonly TABLE_QUIZ_RECORD_DETAIL: string = 'quiz_record_detail';
  static readonly TABLE_WRONG_QUESTION: string = 'wrong_question';
  static readonly TABLE_SEARCH_HISTORY: string = 'search_history';

  static readonly FIELD_ID: string = 'id';
  static readonly FIELD_TITLE: string = 'title';
  static readonly FIELD_AUTHOR: string = 'author';
  static readonly FIELD_DYNASTY: string = 'dynasty';
  static readonly FIELD_CONTENT: string = 'content';
  static readonly FIELD_NOTES: string = 'notes';
  static readonly FIELD_TRANSLATION: string = 'translation';
  static readonly FIELD_CREATED_AT: string = 'created_at';
  static readonly FIELD_POEM_ID: string = 'poem_id';
  static readonly FIELD_CHECK_DATE: string = 'check_date';
  static readonly FIELD_UPDATED_AT: string = 'updated_at';
  static readonly FIELD_SCORE: string = 'score';
  static readonly FIELD_TOTAL: string = 'total';
  static readonly FIELD_QUESTION_TYPE: string = 'question_type';
  static readonly FIELD_QUESTION: string = 'question';
  static readonly FIELD_USER_ANSWER: string = 'user_answer';
  static readonly FIELD_CORRECT_ANSWER: string = 'correct_answer';
  static readonly FIELD_MASTERED: string = 'mastered';
  static readonly FIELD_KEYWORD: string = 'keyword';

  static readonly ROUTE_INDEX: string = 'pages/Index';
  static readonly ROUTE_POEM_LIST: string = 'pages/PoemList';
  static readonly ROUTE_POEM_DETAIL: string = 'pages/PoemDetail';
  static readonly ROUTE_COLLECT_LIST: string = 'pages/CollectList';
  static readonly ROUTE_CHECK_IN: string = 'pages/CheckIn';
  static readonly ROUTE_QUIZ_PAGE: string = 'pages/QuizPage';
  static readonly ROUTE_QUIZ_RESULT: string = 'pages/QuizResult';
  static readonly ROUTE_QUIZ_RECORD: string = 'pages/QuizRecord';
  static readonly ROUTE_WRONG_BOOK: string = 'pages/WrongBook';
  static readonly ROUTE_SEARCH_PAGE: string = 'pages/SearchPage';
  static readonly ROUTE_MINE: string = 'pages/Mine';
  static readonly ROUTE_NOTE_LIST: string = 'pages/NoteList';
  static readonly ROUTE_QUIZ_REVIEW: string = 'pages/QuizReview';

  static readonly PARAM_POEM_ID: string = 'poemId';
  static readonly PARAM_FROM: string = 'from';
  static readonly PARAM_KEYWORD: string = 'keyword';
  static readonly PARAM_DYNASTY: string = 'dynasty';
  static readonly PARAM_AUTHOR: string = 'author';
  static readonly PARAM_RECORD_ID: string = 'recordId';
  static readonly PARAM_WRONG_IDS: string = 'wrongIds';
  static readonly PARAM_DATE: string = 'date';
  static readonly PARAM_FILTER_MASTERED: string = 'filterMastered';

  static readonly STORAGE_DARK_MODE: string = 'darkMode';
  static readonly STORAGE_LAST_PAGE: string = 'lastPage';
  static readonly STORAGE_LAST_POEM_ID: string = 'lastPoemId';
  static readonly STORAGE_FIRST_INIT: string = 'firstInit';

  static readonly PAGE_SIZE: number = 20;
  static readonly QUIZ_QUESTION_COUNT: number = 10;
  static readonly QUIZ_TIME_LIMIT_SECOND: number = 600;
  static readonly QUIZ_SCORE_PER_QUESTION: number = 10;

  static readonly QUESTION_TYPE_FILL: string = 'fill_blank';
  static readonly QUESTION_TYPE_AUTHOR: string = 'author_choice';
  static readonly QUESTION_TYPE_DYNASTY: string = 'dynasty_choice';

  static readonly LOG_DOMAIN: number = 0x0000;
  static readonly LOG_TAG: string = 'PoemStudy';
}
