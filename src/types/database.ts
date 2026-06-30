/**
 * Tipos de la base de datos de Supabase.
 * Mantén este archivo alineado con `supabase/schema.sql` y `migration-ruta-formal.sql`.
 */

export type CourseLevel = "Inicial" | "Intermedio" | "Avanzado";
export type UserRoute = "autoempleo" | "empleo";
export type ResourceCategory =
  | "plantillas"
  | "formalizacion"
  | "estado"
  | "marketing"
  | "comunidad";
export type SubmissionStatus = "pendiente" | "en_revision" | "aprobado" | "rechazado";

export interface Profile {
  id: string;
  full_name: string | null;
  avatar_url: string | null;
  role: "student" | "admin";
  route: UserRoute | null;
  district: string | null;
  age: number | null;
  occupation: string | null;
  income_range: string | null;
  education_level: string | null;
  phone: string | null;
  dni: string | null;
  onboarding_completed: boolean;
  chatbot_answers: Record<string, string> | null;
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
  month_number: number | null;
  milestone: string | null;
  deliverable_desc: string | null;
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

export interface Resource {
  id: string;
  title: string;
  description: string | null;
  category: ResourceCategory;
  url: string;
  icon: string;
  position: number;
  is_external: boolean;
  created_at: string;
}

export interface Deliverable {
  id: string;
  course_id: string;
  title: string;
  description: string | null;
  checklist: string[];
  position: number;
}

export interface DeliverableSubmission {
  id: string;
  user_id: string;
  deliverable_id: string;
  notes: string | null;
  file_url: string | null;
  status: SubmissionStatus;
  feedback: string | null;
  submitted_at: string;
  reviewed_at: string | null;
}

export interface OnboardingData {
  full_name: string;
  dni: string;
  phone: string;
  age: number;
  district: string;
  occupation: string;
  income_range: string;
  education_level: string;
  route: UserRoute;
  chatbot_answers?: Record<string, string>;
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
      resources: { Row: Resource; Insert: Partial<Resource>; Update: Partial<Resource> };
      deliverables: {
        Row: Deliverable;
        Insert: Partial<Deliverable>;
        Update: Partial<Deliverable>;
      };
      deliverable_submissions: {
        Row: DeliverableSubmission;
        Insert: Partial<DeliverableSubmission>;
        Update: Partial<DeliverableSubmission>;
      };
    };
    Views: Record<string, never>;
    Functions: Record<string, never>;
    Enums: Record<string, never>;
  };
}

export interface CourseWithMeta extends Course {
  lessonCount?: number;
  lessonIds?: string[];
  enrolled?: boolean;
}

export interface ModuleWithLessons extends Module {
  lessons: Lesson[];
}

export interface CourseDetail extends Course {
  modules: ModuleWithLessons[];
}

export const RESOURCE_CATEGORY_LABELS: Record<ResourceCategory, string> = {
  plantillas: "Plantillas",
  formalizacion: "Formalización",
  estado: "Herramientas del Estado",
  marketing: "Marketing digital",
  comunidad: "Comunidad",
};

export const LIMA_DISTRICTS = [
  "Ancón", "Ate", "Barranco", "Breña", "Carabayllo", "Chaclacayo", "Chorrillos",
  "Cieneguilla", "Comas", "El Agustino", "Independencia", "Jesús María",
  "La Molina", "La Victoria", "Lima", "Lince", "Los Olivos", "Lurigancho",
  "Lurín", "Magdalena", "Miraflores", "Pachacámac", "Pucusana", "Pueblo Libre",
  "Puente Piedra", "Punta Hermosa", "Punta Negra", "Rímac", "San Bartolo",
  "San Borja", "San Isidro", "San Juan de Lurigancho", "San Juan de Miraflores",
  "San Luis", "San Martín de Porres", "San Miguel", "Santa Anita", "Santa María del Mar",
  "Santa Rosa", "Santiago de Surco", "Surquillo", "Villa El Salvador", "Villa María del Triunfo",
];

export const INCOME_RANGES = [
  "Menos de S/ 1,000",
  "S/ 1,000 – S/ 2,000",
  "S/ 2,000 – S/ 3,500",
  "Más de S/ 3,500",
];

export const EDUCATION_LEVELS = [
  "Secundaria completa",
  "Técnico incompleto",
  "Técnico completo",
  "Universitario incompleto",
  "Universitario completo",
];
