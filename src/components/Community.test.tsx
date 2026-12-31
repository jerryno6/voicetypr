// Community build for personal use. Keep setup and settings usable without a paid account.
import { mockIPC } from "@tauri-apps/api/mocks";
import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { expect, it, vi } from "vitest";
import { LicenseStep } from "@/components/onboarding/LicenseStep";
import { SettingsTab } from "@/components/tabs/SettingsTab";
import { updateService } from "@/services/updateService";

vi.mock("@/lib/community", () => ({ isCommunity: true }));
vi.mock("@/contexts/SettingsContext", () => ({
  useSettings: () => ({ settings: {}, updateSettings: vi.fn() }),
}));

it("finishes setup with the chosen model even before a status response", async () => {
  const finish = vi.fn();
  render(
    <LicenseStep
      pending={false}
      summary={[["Engine", "Whisper"]]}
      caps={["Fn"]}
      holdToTalk={false}
      saving={false}
      telemetryChecked={false}
      telemetryDisabled={false}
      onTelemetryChange={vi.fn()}
      onFinish={finish}
      onOpenGuide={vi.fn()}
    />,
  );
  expect(screen.getByText("Whisper")).toBeInTheDocument();
  expect(screen.queryByText(/trial|license/i)).not.toBeInTheDocument();
  await userEvent.click(screen.getByRole("button", { name: "Start using Voicetypr" }));
  expect(finish).toHaveBeenCalledOnce();
});

it("redirects old license links to General without offering production updates", () => {
  mockIPC(() => false);
  render(<SettingsTab pane="license" onPaneChange={vi.fn()} />);
  expect(screen.getByRole("heading", { name: "General" })).toBeInTheDocument();
  expect(screen.queryByText(/license|account|updates/i)).not.toBeInTheDocument();
});

it("never invokes the updater from automatic or manual checks", async () => {
  const ipc = vi.fn();
  mockIPC(ipc);
  await updateService.checkForUpdatesInBackground();
  await updateService.checkForUpdatesManually();
  await updateService.checkNow();
  expect(ipc).not.toHaveBeenCalled();
});
