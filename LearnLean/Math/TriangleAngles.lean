import Std

/-
The triangle angle sum, following the parallel-line argument of Euclid I.32.
δ and ε are the angles formed at the vertex by a line parallel to the base.
The straight-angle and alternate-interior-angle facts are explicit inputs.
-/

namespace LearnLean.Math.TriangleAngles

theorem triangle_angle_sum (α β γ δ ε : Rat)
    (straight : δ + α + ε = 180)
    (alternate_left : δ = β)
    (alternate_right : ε = γ) : α + β + γ = 180 := by
  calc
    α + β + γ = β + α + γ := by rw [Rat.add_comm α β]
    _ = δ + α + ε := by rw [alternate_left, alternate_right]
    _ = 180 := straight

#eval (70 : Rat) + 50 + 60
#check triangle_angle_sum

end LearnLean.Math.TriangleAngles
