module ApplicationHelper
  include Pagy::Frontend

  STATUS_COLORS = {
    'complete' => 'bg-green-100 text-green-800',
    'partial' => 'bg-yellow-100 text-yellow-800',
    'failed' => 'bg-red-100 text-red-800',
    'processing' => 'bg-blue-100 text-blue-800',
    'pending' => 'bg-gray-100 text-gray-800'
  }.freeze

  def status_badge(status)
    color = STATUS_COLORS.fetch(status.to_s, 'bg-gray-100 text-gray-800')
    tag.span(status.capitalize,
             class: "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium #{color}")
  end

  def file_type_label(file_type)
    file_type.to_s.capitalize
  end

  def sort_link(label, column)
    direction = if params[:sort] == column && params[:direction] == 'asc'
                  'desc'
                else
                  'asc'
                end
    link_to label, files_path(sort: column, direction: direction, search: params[:search]),
            data: { turbo_frame: 'files_table' }
  end
end
