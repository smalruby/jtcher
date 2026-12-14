# 出題の順番を変える。Turbo Frame「course」の中のフォームから送り、枠の中だけ描き直す。
class CoursesController < ApplicationController
  def update
    Current.user.update!(course: params.require(:course))
    render partial: "courses/form", locals: {user: Current.user, saved: true}
  end
end
