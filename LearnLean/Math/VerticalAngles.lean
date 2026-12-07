import Std

/-
Vertically opposite angles, following the angle-chasing argument of Euclid I.15.
Rational degree measures allow fractions. The straight-angle facts are inputs.
This file proves their consequence, rather than deriving a geometry model.
-/

namespace LearnLean.Math.VerticalAngles

-- α and β each share the adjacent angle γ on a straight line.
theorem vertical_angles (α β γ : Rat)
    (first_line : α + γ = 180)
    (second_line : β + γ = 180) : α = β := by
  apply Rat.add_right_cancel γ
  calc
    α + γ = 180 := first_line
    _ = β + γ := second_line.symm

#eval (180 : Rat) - 55
#check vertical_angles

end LearnLean.Math.VerticalAngles
