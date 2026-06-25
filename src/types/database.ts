/**
 * Tipos de la base de datos de Supabase.
 * Mantén este archivo alineado con `supabase/schema.sql`.
 */

export type CourseLevel = "Inicial" | "Intermedio" | "Avanzado";

export interface Profile {
  id: string;
  full_name: string | null;
  avatar_url: string | null;
  role: "student" | "admin";
  created_at: string;
}

export interface Course {
  id: string;
  slug: string;
  title: string;
  summary: string;
  description: string | null;
  level: CourseLevel;
  category: string;
  duration_minutes: number;
  cover_emoji: string;
  accent: string;
  position: number;
  is_published: boolean;
  created_at: string;
}

export interface Module {
  id: string;
  course_id: string;
  title: string;
  position: number;
}

export interface Lesson {
  id: string;
  module_id: string;
  title: string;
  summary: string | null;
  content: string | null;
  video_url: string | null;
  duration_minutes: number;
  position: number;
}

export interface Enrollment {
  id: string;
  user_id: string;
  course_id: string;
  created_at: string;
}

export interface LessonProgress {
  id: string;
  user_id: string;
  lesson_id: string;
  completed: boolean;
  completed_at: string | null;
}

export interface Database {
  public: {
    Tables: {
      profiles: { Row: Profile; Insert: Partial<Profile>; Update: Partial<Profile> };
      courses: { Row: Course; Insert: Partial<Course>; Update: Partial<Course> };
      modules: { Row: Module; Insert: Partial<Module>; Update: Partial<Module> };
      lessons: { Row: Lesson; Insert: Partial<Lesson>; Update: Partial<Lesson> };
      enrollments: {
        Row: Enrollment;
        Insert: Partial<Enrollment>;
        Update: Partial<Enrollment>;
      };
      lesson_progress: {
        Row: LessonProgress;
        Insert: Partial<LessonProgress>;
        Update: Partial<LessonProgress>;
      };
    };
    Views: Record<string, never>;
    Functions: Record<string, never>;
    Enums: Record<string, never>;
  };
}

/* Tipos compuestos que usa la UI */
export interface CourseWithMeta extends Course {
  lessonCount?: number;
  enrolled?: boolean;
}

export interface ModuleWithLessons extends Module {
  lessons: Lesson[];
}

export interface CourseDetail extends Course {
  modules: ModuleWithLessons[];
}
