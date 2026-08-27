export interface FestivalWindow {
  title: string;
  blurb: string;
  storyId: string;
  start: { year: number; month: number; day: number };
  end: { year: number; month: number; day: number };
}

function window(
  title: string,
  blurb: string,
  storyId: string,
  year: number,
  month: number,
  day: number,
  endMonth?: number,
  endDay?: number,
): FestivalWindow {
  return {
    title,
    blurb,
    storyId,
    start: { year, month, day },
    end: { year, month: endMonth ?? month, day: endDay ?? day },
  };
}

const shivaratriBlurb =
  "Tonight is Shivaratri: the story of a hunter who kept its vigil without even meaning to.";
const ramNavamiBlurb =
  "Today marks Ram's birth: a quiet day to revisit where his story begins.";
const guruPurnimaBlurb =
  "Guru Purnima honors the teacher in every tradition: a fitting day for the story of Vyasa and Ganesha.";
const janmashtamiBlurb =
  "Krishna's birthday: the story of the night he was born.";
const ganeshChaturthiBlurb =
  "Ganesh Chaturthi: a fitting day for the story of how he came to be.";
const navratriBlurb =
  "Nine nights for the Devi in her many forms: Mahishasura Mardini tells the story they remember.";
const diwaliBlurb =
  "Diwali: the night Ayodhya lit lamps for Ram's return.";

export const FESTIVAL_WINDOWS: FestivalWindow[] = [
  // 2026
  window("Maha Shivaratri", shivaratriBlurb, "the-hunter-of-shivaratri", 2026, 2, 15),
  window("Ram Navami", ramNavamiBlurb, "rams-birth-and-youth", 2026, 3, 26),
  window("Guru Purnima", guruPurnimaBlurb, "vyasa-and-ganesha", 2026, 7, 29),
  window("Krishna Janmashtami", janmashtamiBlurb, "the-birth-of-krishna", 2026, 9, 4),
  window("Ganesh Chaturthi", ganeshChaturthiBlurb, "the-birth-of-ganesha", 2026, 9, 14),
  window("Navratri", navratriBlurb, "mahishasura-mardini", 2026, 10, 11, 10, 19),
  window("Diwali", diwaliBlurb, "ram-and-sitas-return-and-coronation", 2026, 11, 8),

  // 2027
  window("Maha Shivaratri", shivaratriBlurb, "the-hunter-of-shivaratri", 2027, 3, 6),
  window("Ram Navami", ramNavamiBlurb, "rams-birth-and-youth", 2027, 4, 15),
  window("Guru Purnima", guruPurnimaBlurb, "vyasa-and-ganesha", 2027, 7, 18),
  window("Krishna Janmashtami", janmashtamiBlurb, "the-birth-of-krishna", 2027, 8, 25),
  window("Ganesh Chaturthi", ganeshChaturthiBlurb, "the-birth-of-ganesha", 2027, 9, 4),
  window("Navratri", navratriBlurb, "mahishasura-mardini", 2027, 9, 30, 10, 8),
  window("Diwali", diwaliBlurb, "ram-and-sitas-return-and-coronation", 2027, 10, 29),

  // 2028
  window("Maha Shivaratri", shivaratriBlurb, "the-hunter-of-shivaratri", 2028, 2, 23),
  window("Ram Navami", ramNavamiBlurb, "rams-birth-and-youth", 2028, 4, 3),
  window("Guru Purnima", guruPurnimaBlurb, "vyasa-and-ganesha", 2028, 7, 6),
  window("Krishna Janmashtami", janmashtamiBlurb, "the-birth-of-krishna", 2028, 8, 13),
  window("Ganesh Chaturthi", ganeshChaturthiBlurb, "the-birth-of-ganesha", 2028, 8, 23),
  window("Navratri", navratriBlurb, "mahishasura-mardini", 2028, 9, 19, 9, 27),
  window("Diwali", diwaliBlurb, "ram-and-sitas-return-and-coronation", 2028, 10, 17),
];

export function getTodayFestival(now: Date = new Date()): FestivalWindow | null {
  const y = now.getFullYear();
  const m = now.getMonth() + 1;
  const d = now.getDate();
  const todayNum = y * 10000 + m * 100 + d;

  for (const win of FESTIVAL_WINDOWS) {
    const startNum = win.start.year * 10000 + win.start.month * 100 + win.start.day;
    const endNum = win.end.year * 10000 + win.end.month * 100 + win.end.day;
    if (todayNum >= startNum && todayNum <= endNum) {
      return win;
    }
  }
  return null;
}
