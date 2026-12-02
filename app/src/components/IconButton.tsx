import type { ComponentProps } from "react";
import { Button } from "@heroui/react";
import { Icon, type IconName } from "../design/icons";

interface Props extends Omit<ComponentProps<typeof Button>, "children" | "size" | "variant" | "isDisabled"> {
  icon: IconName;
  /** Accessible name and tooltip text. */
  label: string;
  /** Shortcut shown in the tooltip. */
  kbd?: string;
  size?: number;
  pressed?: boolean;
  disabled?: boolean;
  variant?: "toolbar" | "button";
}

/** Icon-only button: always has an aria-label and a styled tooltip (TooltipHost). */
export function IconButton({ icon, label, kbd, size = 18, pressed, variant = "toolbar", className, disabled, ...rest }: Props) {
  return (
    <Button
      type="button"
      variant={variant === "toolbar" ? "ghost" : "secondary"}
      size="sm"
      isIconOnly
      isDisabled={disabled}
      className={className ? `prism-icon-button ${className}` : "prism-icon-button"}
      aria-label={label}
      aria-pressed={pressed}
      data-tip={label}
      data-kbd={kbd}
      {...rest}
    >
      <Icon name={icon} size={size} />
    </Button>
  );
}
