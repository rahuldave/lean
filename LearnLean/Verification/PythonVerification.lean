import LearnLean.Verification.GeneratedPython

/-
Contracts for the model generated from examples/python_to_verify.py.
The parser/translator and the semantic model are trust boundaries, not proofs
of the whole Python language or CPython's implementation.
-/

namespace LearnLean.Verification.PythonVerification

open PythonModel GeneratedPython

theorem cap_within_limit (limit requested : Int) :
    eval [limit, requested] cap_to_limit ≤ limit := by
  change (if requested ≤ limit then requested else limit) ≤ limit
  split <;> omega

theorem cap_preserves_small (limit requested : Int) (h : requested ≤ limit) :
    eval [limit, requested] cap_to_limit = requested := by
  change (if requested ≤ limit then requested else limit) = requested
  simp [h]

theorem add_two_contract (number : Int) :
    eval [number] add_two = number + 2 := by
  change (number + 1) + 1 = number + 2
  omega

#eval eval [5, 3] cap_to_limit
#eval eval [5, 8] cap_to_limit
#eval eval [-4, -2] cap_to_limit
#eval eval [-7] add_two

end LearnLean.Verification.PythonVerification
