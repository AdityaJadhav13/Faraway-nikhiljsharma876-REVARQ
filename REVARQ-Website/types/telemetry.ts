/**
 * Shared module vocabulary.
 *
 * Only the identifiers the presentation layer needs today. The full telemetry
 * contract — ModuleTelemetry / ArrayOutputTelemetry / DerivedModuleMetrics /
 * SystemTelemetry — lands in Phase 8 alongside the ESP32 client, and will build
 * on these same two types rather than replace them.
 */

/** ARC-6 carries exactly six modules. */
export type PanelId = 1 | 2 | 3 | 4 | 5 | 6;

/**
 * Operating condition of a single module.
 *
 * NOMINAL rather than NORMAL: it is the conventional term for "at the expected
 * operating point" and it is what the condition tables on the page read.
 *
 * NO_DATA exists so the dashboard can distinguish "the module is off" from "the
 * sensor did not answer" — a distinction the marketing sections never need but
 * which must not be retrofitted later.
 */
export type ModuleStatus = "NOMINAL" | "SHADED" | "OFF" | "FAULT" | "NO_DATA";

/**
 * One module's electrical observation.
 *
 * Values are nullable by design: null means "this channel is not being reported"
 * — no sensor, no connection, or, on the marketing page, no measurement to show.
 * Nothing downstream may substitute a number for null.
 */
export interface PanelTelemetry {
  id: PanelId;
  /** Volts. */
  voltage: number | null;
  /** Amperes. */
  current: number | null;
  /** Watts. */
  power: number | null;
  status: ModuleStatus;
}
