import type { Metadata } from "next";
import { requireOwner } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { ActionForm } from "@/components/action-form";
import { updateGym } from "../actions";

export const metadata: Metadata = { title: "Gym settings" };

export default async function SettingsPage() {
  const owner = await requireOwner();
  const supabase = await createClient();
  const { data: gym, error } = await supabase
    .from("gyms")
    .select("name, address, contact_number, operating_hours, monthly_fee_centavos")
    .eq("id", owner.gymId)
    .single();
  if (error) throw new Error(error.message);

  const fields = [
    { name: "name", label: "Gym name", value: gym.name, required: true, max: 200 },
    { name: "address", label: "Address", value: gym.address, max: 300 },
    { name: "contact_number", label: "Contact number", value: gym.contact_number, max: 30 },
    { name: "operating_hours", label: "Operating hours", value: gym.operating_hours, max: 100 },
  ];

  return (
    <div className="flex max-w-xl flex-col gap-6">
      <h1>Gym settings</h1>
      <ActionForm action={updateGym} submitLabel="Save" className="flex flex-col gap-4 card p-5">
        {fields.map((f) => (
          <label key={f.name} className="label">
            {f.label}
            <input name={f.name} defaultValue={f.value ?? ""} required={f.required} maxLength={f.max} className="field" />
          </label>
        ))}
        <label className="label">
          Monthly fee (₱)
          <input
            name="monthly_fee"
            inputMode="decimal"
            required
            pattern="[0-9,]{1,9}(\.[0-9]{1,2})?"
            defaultValue={(gym.monthly_fee_centavos / 100).toFixed(2)}
            aria-describedby="fee-help"
            className="field"
          />
          <span id="fee-help" className="font-normal text-ink-2">
            Applies to new payments only. Past memberships keep the price they were sold at.
          </span>
        </label>
      </ActionForm>
    </div>
  );
}
