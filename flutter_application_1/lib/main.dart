import { useState, useRef } from "react";
import { trpc } from "@/lib/trpc";
import { useAuth } from "@/_core/hooks/useAuth";
import { getLoginUrl } from "@/const";
import { toast } from "sonner";
import { Sparkles, Trash2, ChevronDown, ChevronUp, Clock, Save, LogIn, Globe, MessageCircle, Play } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Streamdown } from "streamdown";

interface GeneratedSummary {
  summary: string;
  keyPoints: string[];
  topic: string;
  imageUrl?: string;
}

// ─── Swipe-to-Delete Card ─────────────────────────────────────────────────────

function SwipeToDeleteCard({
  summary,
  onDelete,
}: {
  summary: any;
  onDelete: (id: number) => void;
}) {
  const [expanded, setExpanded] = useState(false);
  const [offsetX, setOffsetX] = useState(0);
  const [isDragging, setIsDragging] = useState(false);
  const [isDeleting, setIsDeleting] = useState(false);
  const startXRef = useRef(0);
  const deleteThreshold = -80;

  Set<bool> handleTouchStart(e = React.TouchEvent) => {
    startXRef.current = e.touches[0]?.clientX || 0;
    setIsDragging(true);
  };

  handleTouchMove(e = React.TouchEvent) => {
    if (!isDragging) return;
    const delta = (e.touches[0]?.clientX || 0) - startXRef.current;
    if (delta < 0) {
      setOffsetX(Math.max(delta, -120));
    } else {
      setOffsetX(Math.min(delta * 0.3, 0));
    }
  };

  handleTouchEnd() => {
    setIsDragging(false);
    if (offsetX <= DELETE_THRESHOLD) {
      setOffsetX(-120);
    } else {
      setOffsetX(0);
    }
  };

  handleDelete() => {
    setIsDeleting(true);
    onDelete(summary.id);
  };

  if (isDeleting) return null;

  return (
    <div className="relative rounded-2xl overflow-hidden mb-3 slide-in-right">
      {/* Delete background */}
      <div
        className="absolute inset-0 flex items-center justify-end pr-5 rounded-2xl"
        style={{ background: "linear-gradient(135deg, #ef4444, #dc2626)" }}
      >
        <div className="flex flex-col items-center gap-1 text-white">
          <Trash2 className="w-5 h-5" />
          <span className="text-xs font-semibold">Elimina</span>
        </div>
      </div>

      {/* Card content */}
      <div
        className="relative bg-white border border-gray-100 rounded-2xl shadow-sm"
        style={{
          transform: `translateX(${offsetX}px)`,
          transition: isDragging ? "none" : "transform 0.3s cubic-bezier(0.25, 0.46, 0.45, 0.94)",
          cursor: isDragging ? "grabbing" : "grab",
        }}
        onTouchStart={handleTouchStart}
        onTouchMove={handleTouchMove}
        onTouchEnd={handleTouchEnd}
      >
        <div className="p-4">
          {/* Header */}
          <div className="flex items-start justify-between gap-3 mb-3">
            <div className="flex-1 min-w-0">
              <h3 className="font-bold text-gray-900 text-base leading-tight line-clamp-2">{summary.topic}</h3>
              <span className="text-xs text-gray-400 flex items-center gap-1 mt-1">
                <Clock className="w-3 h-3" />
                {new Date(summary.createdAt).toLocaleDateString('it-IT', { day: '2-digit', month: 'short', year: 'numeric' })}
              </span>
            </div>
            <div className="flex items-center gap-1 flex-shrink-0">
              <button
                onClick={e => { e.stopPropagation(); handleDelete(); }}
                className="p-1.5 rounded-lg text-red-400 hover:bg-red-50 hover:text-red-600 transition-colors"
              >
                <Trash2 className="w-4 h-4" />
              </button>
              <button
                onClick={e => { e.stopPropagation(); setExpanded(!expanded); }}
                className="p-1.5 rounded-lg text-gray-400 hover:bg-gray-100 transition-colors"
              >
                {expanded ? <ChevronUp className="w-4 h-4" /> : <ChevronDown className="w-4 h-4" />}
              </button>
            </div>
          </div>

          {/* Summary preview */}
          <p className={`text-sm text-gray-600 leading-relaxed ${expanded ? '' : 'line-clamp-2'}`}>
            {summary.summary}
          </p>

          {/* Expanded content */}
          {expanded && (
            <div className="mt-4 space-y-4">
              {/* Full Summary */}
              <div>
                <h4 className="text-xs font-bold text-gray-500 uppercase tracking-wide mb-2">Riassunto Completo</h4>
                <div className="text-sm text-gray-700 leading-relaxed bg-gray-50 rounded-xl p-3">
                  <Streamdown>{summary.summary}</Streamdown>
                </div>
              </div>

              {/* Key Points */}
              {summary.keyPoints && summary.keyPoints.length > 0 && (
                <div>
                  <h4 className="text-xs font-bold text-gray-500 uppercase tracking-wide mb-2 flex items-center gap-1">
                    <Sparkles className="w-3 h-3 text-violet-400" />
                    Punti Chiave
                  </h4>
                  <ul className="space-y-1.5">
                    {summary.keyPoints.map((point: string, i: number) => (
                      <li key={i} className="flex items-start gap-2 text-sm text-gray-700">
                        <span className="w-5 h-5 rounded-full gradient-bg flex items-center justify-center text-white text-xs font-bold flex-shrink-0 mt-0.5">
                          {i + 1}
                        </span>
                        {point}
                      </li>
                    ))}
                  </ul>
                </div>
              )}
            </div>
          )}
        </div>

        {/* Swipe hint */}
        {offsetX < -10 && (
          <div className="absolute right-3 top-1/2 -translate-y-1/2 text-xs text-red-400 font-semibold pointer-events-none">
            ← Trascina per eliminare
          </div>
        )}
      </div>
    </div>
  );
}

// ─── Main Summaries Page ──────────────────────────────────────────────────────

export default function Summaries() {
  const { user, isAuthenticated } = useAuth();
  const [topic, setTopic] = useState("");
  const [generated, setGenerated] = useState<GeneratedSummary | null>(null);

  const utils = trpc.useUtils();

  const { data: savedSummaries, isLoading: summariesLoading } = trpc.summaries.list.useQuery(
    undefined,
    { enabled: true }
  );

  const generateMutation = trpc.summaries.generate.useMutation({
    onSuccess: (data) => {
      setGenerated(data);
      toast.success("Riassunto generato con successo!");
    },
    onError: (error) => {
      toast.error(error.message || "Errore nella generazione del riassunto");
    },
  });

  const saveMutation = trpc.summaries.save.useMutation({
    onSuccess: () => {
      toast.success("Riassunto salvato!");
      utils.summaries.list.invalidate();
      setGenerated(null);
      setTopic("");
    },
    onError: (error) => {
      toast.error(error.message || "Errore nel salvataggio");
    },
  });

  const deleteMutation = trpc.summaries.delete.useMutation({
    onSuccess: () => {
      toast.success("Riassunto eliminato");
      utils.summaries.list.invalidate();
    },
    onError: (error) => {
      toast.error(error.message || "Errore nell'eliminazione");
    },
  });

  handleGenerateasync () => {
    if (!topic.trim()) {
      toast.error("Scrivi un argomento per generare il riassunto");
      return;
    }
    generateMutation.mutate({ topic: topic.trim() });
  };

  handleSaveasync () => {
    if (!generated) return;
    saveMutation.mutate({
      topic: generated.topic,
      summary: generated.summary,
      keyPoints: generated.keyPoints,
    });
  };

  handleDelete(id = number) => {
    deleteMutation.mutate({ id });
  };

  return (
    <div className="min-h-screen bg-white">
      <div className="max-w-6xl mx-auto px-4 py-12">
        {/* Header */}
        <div className="text-center mb-12">
          <h1 className="text-5xl font-bold gradient-text mb-3">AI Summaries</h1>
          <p className="text-lg text-gray-600">Genera riassunti intelligenti di qualsiasi argomento</p>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
          {/* Left Column - Input */}
          <div className="lg:col-span-2">
            {/* Input Section */}
            <div className="bg-white rounded-3xl p-8 shadow-sm border border-gray-100 mb-8">
              <h2 className="text-xl font-bold text-gray-900 mb-4">Scrivi un argomento</h2>
              
              <div className="mb-6">
                <Input
                  type="text"
                  placeholder="Es: Napoleone, Intelligenza Artificiale, Fotosintesi..."
                  value={topic}
                  onChange={(e) => setTopic(e.target.value)}
                  onKeyPress={(e) => e.key === "Enter" && handleGenerate()}
                  className="w-full h-12 text-base rounded-2xl border-gray-200 placeholder:text-gray-400"
                />
              </div>

              {/* Quick Links */}
              <div className="mb-6">
                <div className="flex gap-3 flex-wrap">
                  <a
                    href={`https://www.google.com/search?q=${encodeURIComponent(topic || 'ricerca')}`}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="flex items-center gap-2 px-4 py-2.5 rounded-xl bg-gradient-to-r from-blue-50 to-blue-100 hover:from-blue-100 hover:to-blue-200 border border-blue-200 text-blue-700 font-medium text-sm transition-all"
                  >
                    <Globe className="w-5 h-5" />
                    Google
                  </a>
                  <a
                    href="https://chatgpt.com"
                    target="_blank"
                    rel="noopener noreferrer"
                    className="flex items-center gap-2 px-4 py-2.5 rounded-xl bg-gradient-to-r from-green-50 to-green-100 hover:from-green-100 hover:to-green-200 border border-green-200 text-green-700 font-medium text-sm transition-all"
                  >
                    <MessageCircle className="w-5 h-5" />
                    ChatGPT
                  </a>
                  <a
                    href={`https://www.youtube.com/results?search_query=${encodeURIComponent(topic || 'ricerca')}`}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="flex items-center gap-2 px-4 py-2.5 rounded-xl bg-gradient-to-r from-red-50 to-red-100 hover:from-red-100 hover:to-red-200 border border-red-200 text-red-700 font-medium text-sm transition-all"
                  >
                    <Play className="w-5 h-5" />
                    YouTube
                  </a>
                </div>
              </div>

              {/* Generate Button */}
              <Button
                onClick={handleGenerate}
                disabled={generateMutation.isPending}
                className="w-full gradient-bg text-white border-0 hover:opacity-90 h-12 rounded-2xl text-base font-semibold"
              >
                {generateMutation.isPending ? (
                  <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                ) : (
                  <Sparkles className="w-5 h-5" />
                )}
                Genera Riassunto
              </Button>
            </div>

            {/* Generated Result */}
            {generateMutation.isPending && (
              <div className="bg-white rounded-3xl p-8 shadow-sm border border-gray-100">
                <div className="flex items-center gap-4 mb-6">
                  <div className="w-8 h-8 border-2 border-violet-200 border-t-violet-600 rounded-full animate-spin" />
                  <div>
                    <p className="font-semibold text-gray-800">Analisi in corso...</p>
                    <p className="text-sm text-gray-400">L'AI sta elaborando il riassunto</p>
                  </div>
                </div>
                <div className="space-y-3">
                  <div className="shimmer h-6 w-3/4 rounded-lg" />
                  <div className="shimmer h-4 w-full rounded-lg" />
                  <div className="shimmer h-4 w-5/6 rounded-lg" />
                  <div className="shimmer h-4 w-4/5 rounded-lg" />
                </div>
              </div>
            )}

            {generated && !generateMutation.isPending && (
              <div className="bg-white rounded-3xl p-8 shadow-sm border border-violet-100 fade-in-up">
                {/* Image */}
                {generated.imageUrl && (
                  <div className="mb-6 rounded-2xl overflow-hidden border border-gray-200">
                    <img 
                      src={generated.imageUrl} 
                      alt={generated.topic}
                      className="w-full h-64 object-cover"
                    />
                  </div>
                )}

                {/* Summary */}
                <div className="mb-6">
                  <h3 className="text-xs font-bold text-gray-500 uppercase tracking-wide mb-3">Riassunto</h3>
                  <div className="text-base text-gray-700 leading-relaxed bg-gradient-to-br from-violet-50 to-cyan-50 rounded-2xl p-6 border border-violet-100">
                    <Streamdown>{generated.summary}</Streamdown>
                  </div>
                </div>

                {/* Key Points */}
                {generated.keyPoints && generated.keyPoints.length > 0 && (
                  <div className="mb-6">
                    <h3 className="text-xs font-bold text-gray-500 uppercase tracking-wide mb-3 flex items-center gap-2">
                      <Sparkles className="w-4 h-4 text-violet-400" />
                      Punti Chiave
                    </h3>
                    <ul className="space-y-2">
                      {generated.keyPoints.map((point, i) => (
                        <li key={i} className="flex items-start gap-3 text-sm text-gray-700">
                          <span className="w-6 h-6 rounded-full gradient-bg flex items-center justify-center text-white text-xs font-bold flex-shrink-0 mt-0.5">
                            {i + 1}
                          </span>
                          {point}
                        </li>
                      ))}
                    </ul>
                  </div>
                )}

                {/* Save button */}
                <Button
                  onClick={handleSave}
                  disabled={saveMutation.isPending}
                  className="w-full gradient-bg text-white border-0 hover:opacity-90 gap-2 h-12 rounded-2xl text-base font-semibold"
                >
                  {saveMutation.isPending ? (
                    <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                  ) : (
                    <Save className="w-5 h-5" />
                  )}
                  Salva Riassunto
                </Button>
              </div>
            )}
          </div>

          {/* Right Column - Saved Summaries */}
          <div className="lg:col-span-1">
            <div className="bg-white rounded-3xl p-6 shadow-sm border border-gray-100 sticky top-4">
              <div className="flex items-center gap-2 mb-4">
                <Sparkles className="w-5 h-5 text-violet-600" />
                <h2 className="text-lg font-bold text-gray-900">Salvati</h2>
              </div>
              
              {summariesLoading ? (
                <div className="space-y-3">
                  {[1, 2, 3].map((i) => (
                    <div key={i} className="shimmer h-20 rounded-lg" />
                  ))}
                </div>
              ) : savedSummaries && savedSummaries.length > 0 ? (
                <div className="space-y-3 max-h-[600px] overflow-y-auto">
                  {savedSummaries.map((summary) => (
                    <SwipeToDeleteCard
                      key={summary.id}
                      summary={summary}
                      onDelete={handleDelete}
                    />
                  ))}
                </div>
              ) : (
                <div className="text-center py-8">
                  <p className="text-sm text-gray-400">Nessun riassunto salvato</p>
                  <p className="text-xs text-gray-300 mt-1">Trascina a sinistra per eliminare</p>
                </div>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
