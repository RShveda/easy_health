class Member < ApplicationRecord
  has_many :conditions, dependent: :destroy
  has_many :medications, dependent: :destroy

  validates :member_id, presence: true, uniqueness: true,
                        format: { with: /\A[A-Za-z0-9]{8}\z/, message: 'must be exactly 8 alphanumeric characters' }
  validates :first_name, :last_name, :phone, :address_1, :city, :state, :zip, presence: true
  validates :date_of_birth, presence: true
  validates :gender, presence: true, inclusion: { in: %w[M F U] }
  validates :language, inclusion: { in: %w[English Spanish Other] }, allow_blank: true
  validates :phone, format: { with: /\A\d{3}-\d{3}-\d{4}\z/, message: 'must be in xxx-xxx-xxxx format' },
                    allow_blank: true
  validates :state, format: { with: /\A[A-Z]{2}\z/, message: 'must be a 2-letter abbreviation' }, allow_blank: true
  validates :zip, format: { with: /\A\d{5}\z/, message: 'must be exactly 5 digits' }, allow_blank: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, message: 'must be a valid email address' },
                    allow_blank: true

  def formatted_address
    parts = [address_1]
    parts << address_2 if address_2.present?
    "#{parts.join(' ')}, #{city}, #{state} #{zip}"
  end
end
