
export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[]

export type Database = {
  
  "graphql_public": {
          Tables: {
            [_ in never]: never
          }
          Views: {
            [_ in never]: never
          }
          Functions: {
            "graphql":
{ Args: { "extensions"?: Json,"operationName"?: string,"query"?: string,"variables"?: Json }; Returns: Json
                           }
          }
          Enums: {
            [_ in never]: never
          }
          CompositeTypes: {
            [_ in never]: never
          }
        },"public": {
          Tables: {
            "body_measurements": {
                  Row: {
                    "id": string,"measured_on": string,"member_id": string,"weight_kg": number
                  }
                  ComputedFields: never
                  Insert: {
                    "id"?: string,"measured_on"?: string,"member_id": string,"weight_kg": number
                  }
                  Update: {
                    "id"?: string,"measured_on"?: string,"member_id"?: string,"weight_kg"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "body_measurements_member_id_fkey"
      columns: ["member_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"coach_details": {
                  Row: {
                    "coach_id": string,"specialty": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "coach_id": string,"specialty"?: string | null
                  }
                  Update: {
                    "coach_id"?: string,"specialty"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "coach_details_coach_id_fkey"
      columns: ["coach_id"]
isOneToOne: true
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"device_tokens": {
                  Row: {
                    "id": string,"platform": string,"token": string,"updated_at": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "id"?: string,"platform": string,"token": string,"updated_at"?: string,"user_id": string
                  }
                  Update: {
                    "id"?: string,"platform"?: string,"token"?: string,"updated_at"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "device_tokens_user_id_fkey"
      columns: ["user_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"feedback": {
                  Row: {
                    "coach_id": string,"created_at": string,"id": string,"member_id": string,"message": string,"workout_log_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "coach_id": string,"created_at"?: string,"id"?: string,"member_id": string,"message": string,"workout_log_id"?: string | null
                  }
                  Update: {
                    "coach_id"?: string,"created_at"?: string,"id"?: string,"member_id"?: string,"message"?: string,"workout_log_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "feedback_coach_id_fkey"
      columns: ["coach_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "feedback_member_id_fkey"
      columns: ["member_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "feedback_workout_log_id_fkey"
      columns: ["workout_log_id"]
isOneToOne: false
      referencedRelation: "workout_logs"
      referencedColumns: ["id"]
    }
                  ]
                },"gyms": {
                  Row: {
                    "address": string | null,"contact_number": string | null,"created_at": string,"id": string,"monthly_fee_centavos": number,"name": string,"operating_hours": string | null,"timezone": string
                  }
                  ComputedFields: never
                  Insert: {
                    "address"?: string | null,"contact_number"?: string | null,"created_at"?: string,"id"?: string,"monthly_fee_centavos": number,"name": string,"operating_hours"?: string | null,"timezone"?: string
                  }
                  Update: {
                    "address"?: string | null,"contact_number"?: string | null,"created_at"?: string,"id"?: string,"monthly_fee_centavos"?: number,"name"?: string,"operating_hours"?: string | null,"timezone"?: string
                  }
                  Relationships: [
                    
                  ]
                },"member_details": {
                  Row: {
                    "coach_id": string | null,"goal": string | null,"height_m": number | null,"member_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "coach_id"?: string | null,"goal"?: string | null,"height_m"?: number | null,"member_id": string
                  }
                  Update: {
                    "coach_id"?: string | null,"goal"?: string | null,"height_m"?: number | null,"member_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "member_details_coach_id_fkey"
      columns: ["coach_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "member_details_member_id_fkey"
      columns: ["member_id"]
isOneToOne: true
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"member_reports": {
                  Row: {
                    "created_at": string,"description": string,"gym_id": string,"id": string,"member_id": string,"report_type": Database["public"]['Enums']["report_type"],"resolved_at": string | null,"resolved_by": string | null,"status": Database["public"]['Enums']["report_status"]
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"description": string,"gym_id": string,"id"?: string,"member_id": string,"report_type": Database["public"]['Enums']["report_type"],"resolved_at"?: string | null,"resolved_by"?: string | null,"status"?: Database["public"]['Enums']["report_status"]
                  }
                  Update: {
                    "created_at"?: string,"description"?: string,"gym_id"?: string,"id"?: string,"member_id"?: string,"report_type"?: Database["public"]['Enums']["report_type"],"resolved_at"?: string | null,"resolved_by"?: string | null,"status"?: Database["public"]['Enums']["report_status"]
                  }
                  Relationships: [
                    {
      foreignKeyName: "member_reports_gym_id_fkey"
      columns: ["gym_id"]
isOneToOne: false
      referencedRelation: "gyms"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "member_reports_member_id_fkey"
      columns: ["member_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "member_reports_resolved_by_fkey"
      columns: ["resolved_by"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"memberships": {
                  Row: {
                    "created_at": string,"created_by": string,"ends_on": string,"fee_centavos": number,"gym_id": string,"id": string,"member_id": string,"starts_on": string,"void_reason": string | null,"voided_at": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by": string,"ends_on": string,"fee_centavos": number,"gym_id": string,"id"?: string,"member_id": string,"starts_on": string,"void_reason"?: string | null,"voided_at"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string,"ends_on"?: string,"fee_centavos"?: number,"gym_id"?: string,"id"?: string,"member_id"?: string,"starts_on"?: string,"void_reason"?: string | null,"voided_at"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "memberships_created_by_fkey"
      columns: ["created_by"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "memberships_gym_id_fkey"
      columns: ["gym_id"]
isOneToOne: false
      referencedRelation: "gyms"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "memberships_member_id_fkey"
      columns: ["member_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"notifications": {
                  Row: {
                    "body": string | null,"created_at": string,"id": string,"kind": string,"link": Json | null,"read_at": string | null,"title": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "body"?: string | null,"created_at"?: string,"id"?: string,"kind": string,"link"?: Json | null,"read_at"?: string | null,"title": string,"user_id": string
                  }
                  Update: {
                    "body"?: string | null,"created_at"?: string,"id"?: string,"kind"?: string,"link"?: Json | null,"read_at"?: string | null,"title"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "notifications_user_id_fkey"
      columns: ["user_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"profiles": {
                  Row: {
                    "avatar_path": string | null,"birthday": string | null,"created_at": string,"deactivated_at": string | null,"full_name": string,"gym_id": string,"id": string,"role": Database["public"]['Enums']["app_role"],"sex": string | null,"username": string
                  }
                  ComputedFields: never
                  Insert: {
                    "avatar_path"?: string | null,"birthday"?: string | null,"created_at"?: string,"deactivated_at"?: string | null,"full_name": string,"gym_id": string,"id": string,"role"?: Database["public"]['Enums']["app_role"],"sex"?: string | null,"username": string
                  }
                  Update: {
                    "avatar_path"?: string | null,"birthday"?: string | null,"created_at"?: string,"deactivated_at"?: string | null,"full_name"?: string,"gym_id"?: string,"id"?: string,"role"?: Database["public"]['Enums']["app_role"],"sex"?: string | null,"username"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "profiles_gym_id_fkey"
      columns: ["gym_id"]
isOneToOne: false
      referencedRelation: "gyms"
      referencedColumns: ["id"]
    }
                  ]
                },"template_exercises": {
                  Row: {
                    "id": string,"name": string,"notes": string | null,"position": number,"reps": number | null,"sets": number | null,"template_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "id"?: string,"name": string,"notes"?: string | null,"position": number,"reps"?: number | null,"sets"?: number | null,"template_id": string
                  }
                  Update: {
                    "id"?: string,"name"?: string,"notes"?: string | null,"position"?: number,"reps"?: number | null,"sets"?: number | null,"template_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "template_exercises_template_id_fkey"
      columns: ["template_id"]
isOneToOne: false
      referencedRelation: "workout_templates"
      referencedColumns: ["id"]
    }
                  ]
                },"workout_assignments": {
                  Row: {
                    "coach_id": string,"id": string,"member_id": string,"responded_at": string | null,"sent_at": string,"snapshot": NonNullable<Json>,"status": Database["public"]['Enums']["assignment_status"],"template_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "coach_id": string,"id"?: string,"member_id": string,"responded_at"?: string | null,"sent_at"?: string,"snapshot": NonNullable<Json>,"status"?: Database["public"]['Enums']["assignment_status"],"template_id"?: string | null
                  }
                  Update: {
                    "coach_id"?: string,"id"?: string,"member_id"?: string,"responded_at"?: string | null,"sent_at"?: string,"snapshot"?: NonNullable<Json>,"status"?: Database["public"]['Enums']["assignment_status"],"template_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "workout_assignments_coach_id_fkey"
      columns: ["coach_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "workout_assignments_member_id_fkey"
      columns: ["member_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "workout_assignments_template_id_fkey"
      columns: ["template_id"]
isOneToOne: false
      referencedRelation: "workout_templates"
      referencedColumns: ["id"]
    }
                  ]
                },"workout_logs": {
                  Row: {
                    "assignment_id": string | null,"created_at": string,"id": string,"member_id": string,"notes": string | null,"performed_on": string
                  }
                  ComputedFields: never
                  Insert: {
                    "assignment_id"?: string | null,"created_at"?: string,"id"?: string,"member_id": string,"notes"?: string | null,"performed_on"?: string
                  }
                  Update: {
                    "assignment_id"?: string | null,"created_at"?: string,"id"?: string,"member_id"?: string,"notes"?: string | null,"performed_on"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "workout_logs_assignment_id_fkey"
      columns: ["assignment_id"]
isOneToOne: false
      referencedRelation: "workout_assignments"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "workout_logs_member_id_fkey"
      columns: ["member_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"workout_templates": {
                  Row: {
                    "coach_id": string,"created_at": string,"id": string,"name": string,"notes": string | null,"times_per_week": number | null,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "coach_id": string,"created_at"?: string,"id"?: string,"name": string,"notes"?: string | null,"times_per_week"?: number | null,"updated_at"?: string
                  }
                  Update: {
                    "coach_id"?: string,"created_at"?: string,"id"?: string,"name"?: string,"notes"?: string | null,"times_per_week"?: number | null,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "workout_templates_coach_id_fkey"
      columns: ["coach_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                }
          }
          Views: {
            "membership_status": {
                  Row: {
                    "created_at": string,"created_by": string,"ends_on": string,"fee_centavos": number,"gym_id": string,"id": string,"member_id": string,"starts_on": string,"status": string | null,"void_reason": string | null,"voided_at": string | null
                  }
                  ComputedFields: never
                  Relationships: [
                    {
      foreignKeyName: "memberships_created_by_fkey"
      columns: ["created_by"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "memberships_gym_id_fkey"
      columns: ["gym_id"]
isOneToOne: false
      referencedRelation: "gyms"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "memberships_member_id_fkey"
      columns: ["member_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                }
          }
          Functions: {
            "add_membership":
{ Args: { "p_member": string,"p_months": number }; Returns: string
                           },
"assign_coach":
{ Args: { "p_coach": string,"p_member": string }; Returns: undefined
                           },
"deactivate_user":
{ Args: { "p_user": string }; Returns: undefined
                           },
"register_device_token":
{ Args: { "p_platform": string,"p_token": string }; Returns: undefined
                           },
"resolve_report":
{ Args: { "p_report": string }; Returns: undefined
                           },
"send_template":
{ Args: { "p_member": string,"p_template": string }; Returns: string
                           },
"set_user_role":
{ Args: { "p_role": Database["public"]['Enums']["app_role"],"p_user": string }; Returns: undefined
                           },
"void_membership":
{ Args: { "p_membership": string,"p_reason": string }; Returns: undefined
                           }
          }
          Enums: {
            "app_role": "member"|"coach"|"owner","assignment_status": "pending"|"accepted"|"rejected","report_status": "pending"|"resolved","report_type": "coach"|"facility"|"app"|"other"
          }
          CompositeTypes: {
            [_ in never]: never
          }
        }
}

type DatabaseWithoutInternals = Omit<Database, '__InternalSupabase'>

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
  ? (DefaultSchema["Tables"] & DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
      Row: infer R
    }
    ? R
    : never
  : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
  ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
      Insert: infer I
    }
    ? I
    : never
  : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
  ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
      Update: infer U
    }
    ? U
    : never
  : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never = never
> = DefaultSchemaEnumNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
  ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
  : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never = never
> = PublicCompositeTypeNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
  ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
  : never

export const Constants = {
  "graphql_public": {
          Enums: {
            
          }
        },"public": {
          Enums: {
            "app_role": ["member", "coach", "owner"],"assignment_status": ["pending", "accepted", "rejected"],"report_status": ["pending", "resolved"],"report_type": ["coach", "facility", "app", "other"]
          }
        }
} as const
