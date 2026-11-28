import { useState } from 'react'
import { ClipboardCheck, Star, X, Check, AlertCircle, Clock } from 'lucide-react'
import { Card } from '../ui/Card'
import Button from '../ui/Button'
import Badge from '../ui/Badge'
import Modal from '../ui/Modal'
import { FormGroup, Textarea } from '../ui/Field'
import { servicesAPI } from '../../services/api'
import { useToast } from '../../hooks/useToast'

const DEM_LABEL = { Pending: 'En attente', Accepted: 'Acceptée', Rejected: 'Refusée/Annulée', Expired: 'Expirée' }
const DEM_BADGE = { Pending: 'pending', Accepted: 'resolved', Rejected: 'cancelled', Expired: 'urgent' }

function StarPicker({ value, onChange }) {
  const [hov, setHov] = useState(0)
  return (
    <div className="flex gap-1">
      {[1,2,3,4,5].map(i => (
        <button key={i} type="button"
          onMouseEnter={() => setHov(i)} onMouseLeave={() => setHov(0)}
          onClick={() => onChange(i)}
          className="text-3xl cursor-pointer hover:scale-110 transition-transform"
          style={{ color: (hov || value) >= i ? '#F59E0B' : '#D1D5DB' }}
        >★</button>
      ))}
    </div>
  )
}

export default function CitizenDemandsPanel({ demands = [], setDemands }) {
  const { toast } = useToast()
  const [rateModal, setRateModal] = useState({ open: false, demand: null })
  const [rating, setRating]       = useState(0)
  const [comment, setComment]     = useState('')
  const [saving, setSaving]       = useState(false)

  // Check if demand is within 24h cancel window
  function canCancel(d) {
    if (d.status !== 'Pending') return false
    const hrs = (Date.now() - new Date(d.createdAt)) / 3600000
    return hrs <= 24
  }

  // Returns hours remaining in cancel window
  function hoursLeft(d) {
    const hrs = 24 - ((Date.now() - new Date(d.createdAt)) / 3600000)
    return Math.max(0, hrs).toFixed(1)
  }

  async function handleCancel(d) {
    if (!window.confirm(`Annuler la demande pour "${d.serviceName}" ?`)) return
    try {
      await servicesAPI.cancelMyDemand(d.serviceId || d._id, d._id)
      setDemands(prev => prev.map(x => x._id === d._id ? { ...x, status: 'Rejected' } : x))
      toast('Demande annulée ✓', 'ok')
    } catch (e) {
      toast(e?.response?.data?.message || 'Erreur lors de l\'annulation', 'err')
    }
  }

  async function handleRate() {
    if (!rating) { toast('Choisissez une note', 'err'); return }
    setSaving(true)
    try {
      const d = rateModal.demand
      await servicesAPI.rate(d.serviceId, rating, comment)
      setDemands(prev => prev.map(x => x._id === d._id ? { ...x, rated: true, userRating: rating } : x))
      toast(`Note ${rating}/5 enregistrée ✓`, 'ok')
      setRateModal({ open: false, demand: null })
      setRating(0); setComment('')
    } catch (e) {
      toast(e?.response?.data?.message || 'Erreur', 'err')
    } finally {
      setSaving(false)
    }
  }

  if (demands.length === 0) {
    return (
      <div className="text-center py-16 text-t3">
        <ClipboardCheck size={36} className="mx-auto mb-3 opacity-25" />
        <p className="text-[14px] font-medium">Aucune demande de service</p>
        <p className="text-[13px] mt-1">Accédez aux services municipaux pour soumettre une demande</p>
      </div>
    )
  }

  return (
    <>
      <div className="space-y-3">
        {demands.map(d => {
          const cancelable  = canCancel(d)
          const isCompleted = d.status === 'Accepted'
          const isRated     = d.rated || d.userRating
          return (
            <div key={d._id || d.id} className="bg-white border border-border rounded-[12px] p-4 hover:shadow-sm transition-all">
              <div className="flex items-start justify-between gap-3 flex-wrap">
                <div className="flex-1 min-w-0">
                  <div className="flex items-center gap-2 mb-1 flex-wrap">
                    <span className="font-syne text-[14px] font-bold truncate">{d.serviceName || 'Service'}</span>
                    <Badge status={DEM_BADGE[d.status] || 'pending'}>{DEM_LABEL[d.status] || d.status}</Badge>
                    {d.serviceCategory && (
                      <span className="text-[11px] px-2 py-0.5 rounded bg-muted text-t2 border border-border font-medium">{d.serviceCategory}</span>
                    )}
                  </div>
                  <div className="flex items-center gap-3 text-[12px] text-t3">
                    <span>#{String(d._id || '').slice(-6)}</span>
                    <span>·</span>
                    <span>{d.createdAt ? new Date(d.createdAt).toLocaleDateString('fr-FR', { day: 'numeric', month: 'long', year: 'numeric' }) : '—'}</span>
                    {d.status === 'Pending' && (
                      <>
                        <span>·</span>
                        <span className={`flex items-center gap-1 ${cancelable ? 'text-warning' : 'text-danger'}`}>
                          <Clock size={11} />
                          {cancelable ? `Annulable encore ${hoursLeft(d)}h` : 'Délai d\'annulation dépassé'}
                        </span>
                      </>
                    )}
                  </div>
                  {d.notes && <p className="text-[12.5px] text-t2 mt-1 italic">Note : {d.notes}</p>}
                  {d.status === 'Rejected' && d.notes && (
                    <p className="text-[12px] text-danger mt-1">Motif : {d.notes}</p>
                  )}
                </div>

                <div className="flex items-center gap-2 shrink-0">
                  {/* BF10: Cancel within 24h */}
                  {cancelable && (
                    <Button variant="danger" size="sm" onClick={() => handleCancel(d)}>
                      <X size={12} /> Annuler
                    </Button>
                  )}
                  {/* BF10: Rate completed demand */}
                  {isCompleted && !isRated && (
                    <Button variant="accent" size="sm" onClick={() => setRateModal({ open: true, demand: d })}>
                      <Star size={12} /> Évaluer
                    </Button>
                  )}
                  {isCompleted && isRated && (
                    <div className="flex items-center gap-1 text-[12px] text-success font-medium">
                      <Check size={13} /> Évalué ({d.userRating}/5)
                    </div>
                  )}
                </div>
              </div>
            </div>
          )
        })}
      </div>

      {/* Rate Modal */}
      <Modal
        open={rateModal.open}
        onClose={() => { setRateModal({ open: false, demand: null }); setRating(0); setComment('') }}
        title={`Évaluer — ${rateModal.demand?.serviceName}`}
        size="sm"
        footer={<>
          <Button variant="outline" onClick={() => { setRateModal({ open: false, demand: null }); setRating(0); setComment('') }}>Annuler</Button>
          <Button variant="primary" onClick={handleRate} disabled={saving || !rating}>{saving ? 'Envoi…' : 'Envoyer l\'évaluation'}</Button>
        </>}
      >
        <div className="space-y-4 py-2">
          <div>
            <p className="text-[13px] font-semibold mb-3">Quelle note donnez-vous à ce service ?</p>
            <StarPicker value={rating} onChange={setRating} />
            {rating > 0 && (
              <p className="text-[12px] text-t3 mt-2">
                {rating === 5 ? '😍 Excellent' : rating === 4 ? '😊 Très bien' : rating === 3 ? '🙂 Bien' : rating === 2 ? '😐 Moyen' : '😞 Décevant'}
              </p>
            )}
          </div>
          <FormGroup label="Commentaire (optionnel)">
            <Textarea
              placeholder="Partagez votre expérience avec ce service…"
              value={comment}
              onChange={e => setComment(e.target.value)}
            />
          </FormGroup>
        </div>
      </Modal>
    </>
  )
}
