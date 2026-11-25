export class Note {
  id: number = 0;
  poemId: number = 0;
  content: string = '';
  updatedAt: number = 0;
}

export class NoteWithPoem {
  id: number = 0;
  poemId: number = 0;
  content: string = '';
  updatedAt: number = 0;
  title: string = '';
  author: string = '';
  dynasty: string = '';
}
