# ノート(補完ノート・図解)。PC は左に一覧、右の Turbo Frame「note」に中身。
class NotesController < ApplicationController
  def index
    @notes = Note.active.ordered
    @chapters = Chapter.ordered.index_by(&:number)
    @note = (Note.active.where(chapter_number: params[:chapter]).ordered.first if params[:chapter]) || @notes.first
  end

  def show
    @note = Note.active.find_by!(key: params[:key])
    return render(partial: "notes/note_frame", locals: {note: @note}) if turbo_frame_request?

    @notes = Note.active.ordered
    @chapters = Chapter.ordered.index_by(&:number)
    render :index
  end
end
