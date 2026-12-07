import LearnLean.Math.TriangleAngles

/- The exterior angle of a triangle, another conclusion in Euclid I.32. -/

namespace LearnLean.Math.ExteriorAngle

theorem exterior_angle (α β γ exterior : Rat)
    (triangle_sum : α + β + γ = 180)
    (straight : γ + exterior = 180) : exterior = α + β := by
  apply Rat.add_left_cancel γ
  calc
    γ + exterior = 180 := straight
    _ = α + β + γ := triangle_sum.symm
    _ = γ + (α + β) := Rat.add_comm (α + β) γ

-- Reuse the preceding lesson to supply the triangle-sum fact.
theorem exterior_from_parallel (α β γ δ ε exterior : Rat)
    (vertex_line : δ + α + ε = 180)
    (alternate_left : δ = β)
    (alternate_right : ε = γ)
    (base_line : γ + exterior = 180) : exterior = α + β := by
  apply exterior_angle α β γ exterior
  · exact TriangleAngles.triangle_angle_sum α β γ δ ε
      vertex_line alternate_left alternate_right
  · exact base_line

#eval (70 : Rat) + 50
#eval (180 : Rat) - 60
#check exterior_angle

end LearnLean.Math.ExteriorAngle
