# Usage examples for the senses of English NUIG (MWSA)

The English NUIG dataset of [MWSA](https://github.com/elexis-eu/MWSA) (Ahmadi et al., 2020) aligns the senses of WordNet with the senses of Webster's 1913 dictionary. It has a definition for each sense, but no usage example.

This repository adds usage examples to the senses. The original content (senses, definitions, alignments) is not changed, and the alignments are never used to choose an example.

## Files

| Path | Content |
|---|---|
| `mwsa_examples.ipynb` | the whole pipeline |
| `run.sh` | runs it |
| `data/original/` | the original dataset `EN_NUIG_MWSA_1.json`, unchanged, with its licence |
| `output/EN_NUIG_MWSA_1_examples.json` | **the final file** |
| `output/known_examples.jsonl.gz` | sentences whose sense is known |
| `output/corpus_candidates.jsonl.gz` | corpus sentences, before sense prediction |
| `output/translations.jsonl.gz` | every translation, accepted or not, with the reason |
| `output/generations.jsonl.gz` | every generated sentence, accepted or not, with the reason |
| `output/dropped.csv` | sentences removed, with the reason |
| `output/senses_without_example.csv` | senses for which nothing was accepted |
| `output/statistics.csv` | number of sentences and senses, per dictionary and source |
| `output/run_info.json` | settings and library versions of the run |

The files in `output/` are written by the notebook.

## How the examples are collected

1. **Known sense.** Examples of WordNet 3.0, Webster's 1913 and Open English WordNet 2025; sentences of SemCor and UFSAC in which the target word is tagged with the WordNet sense.
2. **Corpora.** Sentences with the target word from 10,000 books of PG-19, and from Wikipedia, FineWeb, OANC and NLTK Gutenberg. Dictionaries and similar books are left out of PG-19.
3. **Cleaning.** Markup and duplicates are removed; the target word must have the part of speech of the entry.
4. **Sense prediction.** GlossBERT compares a sentence with the definitions. A sentence is kept for a sense only above a strict threshold.
5. **Translation.** Examples of the Italian, Danish and Polish wordnets, which are linked to WordNet, are translated by an open LLM. The model is not told the target word. A translation is kept only if the target word appears in it by itself.
6. **Generation.** The same LLM writes sentences, only for senses that have no example from steps 1 to 5. It sees the definitions of one dictionary only.

Translated and generated sentences are also checked with GlossBERT against the definition of their sense.

The LLM is [Gemma 4 31B](https://huggingface.co/google/gemma-4-31B-it), loaded in 4 bits.

## Format

Each sense keeps its original fields and gets up to four new ones:

| Field | Who decided the sense |
|---|---|
| `known examples` | the dictionary, or a human tag |
| `predicted examples` | GlossBERT |
| `translated examples` | the foreign wordnet; the English text is by the LLM |
| `generated examples` | the definition; the sentence is by the LLM |

```json
{
  "#text": "rising above the level; protuberant.",
  "known examples": [
    {"text": "So high as heaved the tumid hills.", "target": [22, 27], "source": "Webster 1913"}
  ]
}
```

- `target`: position of the target word in the text (start, end).
- `fit score`: GlossBERT's score for the sentence and the definition (above 0: it fits).
- `probability`: share of this sense among the senses of the word in the same dictionary.
- `from sense`: for a predicted example, the definition of the sense it belongs to in the other dictionary; empty for a corpus sentence. **When a pair of senses is compared, leave out the examples of one sense that come from the other:** the same sentence on both sides gives the answer away.

## Running it

Python 3.10 or later, about 20 GB of free GPU memory, and about 75 GB of disk space (62 GB for the LLM).

```bash
python3 -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt
bash run.sh trial    # 8 entries, to check that everything works
bash run.sh full     # the whole dataset
bash run.sh log      # progress
```

All resources are downloaded by the notebook. A copy of the notebook with its outputs is saved in `work/` during the run. An interrupted run continues from the steps saved there.

## Sources and licences

The sentences keep the licence of their source.

| Source | Licence | Reference |
|---|---|---|
| MWSA, English NUIG | Apache 2.0 | Ahmadi et al. (2020), *A Multilingual Evaluation Dataset for Monolingual Word Sense Alignment*, LREC |
| WordNet 3.0 | WordNet licence | Fellbaum (1998), *WordNet: An Electronic Lexical Database*, MIT Press |
| Webster's 1913 ([Project Gutenberg 29765](https://www.gutenberg.org/ebooks/29765)) | public domain (USA) | |
| SemCor | see NLTK data | Miller et al. (1993), *A Semantic Concordance*, HLT |
| [Open English WordNet 2025](https://en-word.net/) | CC BY 4.0 | McCrae et al. (2019), *English WordNet 2019: An Open-Source WordNet for English*, GWC |
| [UFSAC 2.1](https://github.com/getalp/UFSAC) | MIT; its corpora have their own terms | Vial et al. (2018), *UFSAC: Unification of Sense Annotated Corpora and Tools*, LREC |
| [PG-19](https://huggingface.co/datasets/emozilla/pg19) | Apache 2.0; books in the public domain (USA) | [Rae et al. (2020)](https://arxiv.org/abs/1911.05507), *Compressive Transformers for Long-Range Sequence Modelling*, ICLR |
| [Wikipedia](https://huggingface.co/datasets/wikimedia/wikipedia), dump of 1 November 2023 | CC BY-SA 3.0, GFDL | |
| [FineWeb](https://huggingface.co/datasets/HuggingFaceFW/fineweb), `sample-10BT` | ODC-By | [Penedo et al. (2024)](https://arxiv.org/abs/2406.17557), *The FineWeb Datasets: Decanting the Web for the Finest Text Data at Scale*, NeurIPS |
| [OANC](https://anc.org/data/oanc/) | free for any use | Ide and Suderman (2004), *The American National Corpus First Release*, LREC |
| NLTK, and its Gutenberg selection | public domain texts | Bird et al. (2009), *Natural Language Processing with Python*, O'Reilly |
| [MultiWordNet](https://github.com/omwn/omw-data) (Italian) | CC BY 3.0 | Pianta et al. (2002), *MultiWordNet: Developing an Aligned Multilingual Database*, GWC |
| [DanNet](https://github.com/kuhumcst/DanNet) | CC BY-SA 4.0 | Pedersen et al. (2009), *DanNet: The Challenge of Compiling a Wordnet for Danish by Reusing a Monolingual Dictionary*, LRE |
| [plWordNet 4.5](https://clarin-pl.eu/dspace/handle/11321/834) | plWordNet licence | Maziarz et al. (2016), *plWordNet 3.0: A Comprehensive Lexical-Semantic Resource*, COLING |
| [Collaborative Interlingual Index](https://github.com/globalwordnet/cili) | CC BY 4.0 | Bond et al. (2016), *CILI: the Collaborative Interlingual Index*, GWC |
| [GlossBERT](https://github.com/HSLCY/GlossBERT) (model) | MIT | [Huang et al. (2019)](https://aclanthology.org/D19-1355/), *GlossBERT: BERT for Word Sense Disambiguation with Gloss Knowledge*, EMNLP |
| [Gemma 4 31B](https://huggingface.co/google/gemma-4-31B-it) (model) | Apache 2.0 | [Gemma 4 Technical Report (2026)](https://arxiv.org/abs/2607.02770) |
