import Std

/-
A small semantic model for a restricted Python subset.
Inputs are built-in integers. Calls, mutation, loops, exceptions, floating point,
objects, subclasses, and the rest of Python are not represented here.
The translator checks argument indices before emitting these trees.
-/

namespace LearnLean.Verification.PythonModel

inductive Expr where
  | arg (index : Nat)
  | literal (value : Int)
  | add (left right : Expr)
  | sub (left right : Expr)
  | neg (value : Expr)
  deriving Repr

inductive Program where
  | ret (value : Expr)
  | branch (left right : Expr) (yes no : Program)
  deriving Repr

def evalExpr (arguments : List Int) : Expr → Int
  | .arg index => arguments.getD index 0
  | .literal value => value
  | .add left right => evalExpr arguments left + evalExpr arguments right
  | .sub left right => evalExpr arguments left - evalExpr arguments right
  | .neg value => -evalExpr arguments value

-- A branch compares its expressions with ≤, just like the supported Python if.
def eval (arguments : List Int) : Program → Int
  | .ret value => evalExpr arguments value
  | .branch left right yes no =>
      if evalExpr arguments left ≤ evalExpr arguments right
      then eval arguments yes else eval arguments no

def exprInScope (arity : Nat) : Expr → Bool
  | .arg index => index < arity
  | .literal _ => true
  | .add left right | .sub left right => exprInScope arity left && exprInScope arity right
  | .neg value => exprInScope arity value

def inScope (arity : Nat) : Program → Bool
  | .ret value => exprInScope arity value
  | .branch left right yes no =>
      exprInScope arity left && exprInScope arity right && inScope arity yes && inScope arity no

end LearnLean.Verification.PythonModel
